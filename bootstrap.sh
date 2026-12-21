#!/usr/bin/env bash
#
# bootstrap.sh - run once, after cloning this repo onto a fresh machine.
#
# Usage: ./bootstrap.sh <host>
#
# Clones the private secrets repo, installs this machine's hardware
# config into system/hosts/<host>, makes the machine a sops recipient
# with its own post-quantum key, switches to the flake, and stows the
# dotfiles.
#
# Before running: system/hosts/<host>/default.nix and
# nixosConfigurations.<host> in flake.nix must exist (see README.md).

set -euo pipefail

readonly host_name="${1:?usage: bootstrap.sh <host>}"

script_path=$(realpath "${BASH_SOURCE[0]}")
repo_dir=$(dirname "$script_path")
readonly script_path repo_dir

readonly secrets_repo="Tristanlee3401/nixos_secrets"
readonly secrets_dir="${HOME}/nixos_secrets"
readonly sops_config="${secrets_dir}/.sops.yaml"
readonly secrets_file="${secrets_dir}/secrets.yaml"

readonly host_dir="system/hosts/${host_name}"
readonly host_key="/var/lib/sops-nix/age_key"
readonly admin_key="${HOME}/.config/sops/age/admin.key.age"

readonly hardware_config_source="/etc/nixos/hardware-configuration.nix"
readonly hardware_config_target="${host_dir}/hardware-configuration.nix"

readonly dotfiles_dir="dotfiles"
readonly git_identity="${repo_dir}/dotfiles/git/.config/git/config"

readonly -a required_tools=(age gh git sops stow)

# A fresh install may not have flakes enabled yet.
export NIX_CONFIG="experimental-features = nix-command flakes"

# If the admin key was copied here, sops can re-encrypt on this machine.
export SOPS_AGE_KEY_CMD="age -d ${admin_key}"

log() {
	echo "==> $*"
}

die() {
	echo "ERROR: $*" >&2
	exit 1
}

all_tools_present() {
	local tool
	for tool in "${required_tools[@]}"; do
		command -v "$tool" >/dev/null || return 1
	done
}

# Minimal installs lack these tools; re-running inside nix-shell spares
# the user from having to remember them.
ensure_tools() {
	all_tools_present && return

	log "Missing tools, re-launching inside nix-shell..."
	exec nix-shell -p "${required_tools[@]}" \
		--run "bash '$script_path' '$host_name'"
}

# The dotfiles are not stowed yet, so take the name and email from them.
# Signing is off: the signing key only arrives with the secrets.
commit() {
	GIT_CONFIG_GLOBAL="$git_identity" git -c commit.gpgsign=false \
		commit "$@"
}

check_host_exists() {
	[[ -f "${host_dir}/default.nix" ]] ||
		die "${host_dir}/default.nix not found. Create the host first."
	grep -q "nixosConfigurations.${host_name} " flake.nix ||
		die "nixosConfigurations.${host_name} not found in flake.nix."
}

# This machine has no GitHub SSH key yet, so sign in over HTTPS.
ensure_github_login() {
	gh auth status >/dev/null 2>&1 || gh auth login --git-protocol https
	gh auth setup-git
}

clone_secrets() {
	[[ -d "$secrets_dir/.git" ]] && return

	log "Cloning ${secrets_repo}..."
	gh repo clone "$secrets_repo" "$secrets_dir"
}

copy_hardware_config() {
	[[ -f "$hardware_config_source" ]] ||
		die "$hardware_config_source not found." \
			"Run nixos-generate-config first."

	log "Installing this machine's hardware configuration..."
	cp "$hardware_config_source" "$hardware_config_target"
	git add "$hardware_config_target"
	git diff --cached --quiet ||
		commit -m "Add: ${host_name} hardware configuration"
}

# sops-nix decrypts with this machine's own post-quantum key, made here
# so it never leaves the machine.
ensure_host_key() {
	sudo test -f "$host_key" && return

	log "Generating this machine's post-quantum key..."
	sudo mkdir -p "$(dirname "$host_key")"
	sudo sh -c "umask 077 && $(command -v age-keygen) -pq -o '$host_key'"
}

host_recipient() {
	sudo "$(command -v age-keygen)" -y "$host_key"
}

# The key is listed in .sops.yaml: future re-encryptions include it.
is_listed_recipient() {
	grep -qF "$(host_recipient)" "$sops_config"
}

# secrets.yaml names every key it is encrypted for, so this host can
# decrypt only once its key appears there.
can_decrypt() {
	grep -qF "$(host_recipient)" "$secrets_file"
}

# .sops.yaml has a single 'age:' line; the key is appended to it.
add_recipient() {
	log "Adding this machine's key to .sops.yaml..."
	sed -i "s|^\(\s*age: .*\)$|\1, $(host_recipient)|" "$sops_config"
	is_listed_recipient || die "Could not add the key to $sops_config."
}

# Commits whatever is staged in the secrets repo, if anything, and pushes.
push_secrets() {
	(
		cd "$secrets_dir"
		git add .sops.yaml secrets.yaml
		git diff --cached --quiet || commit -m "$1"
		git push
	)
}

# Re-encrypting needs the admin key: copied to this machine, or on
# another machine. In that case the new key is pushed first, so the
# other machine only pulls.
reencrypt_secrets() {
	log "Re-encrypting $secrets_file for this machine..."
	if [[ -f "$admin_key" ]] &&
		(cd "$secrets_dir" && sops updatekeys -y secrets.yaml); then
		push_secrets "Add: ${host_name} key"
		return
	fi

	push_secrets "Add: ${host_name} key to .sops.yaml"
	cat <<EOF

Could not re-encrypt here (no admin key). On a machine that has it, run:

    cd ~/nixos_secrets && git pull
    sops updatekeys secrets.yaml
    git commit -am "Update: secrets re-encrypted for ${host_name}" && git push

EOF
	read -rp "Press Enter once that is pushed..."
	git -C "$secrets_dir" pull --ff-only
}

# Checking up front, instead of inferring it from a failed switch, means
# a failed switch always signals a real error.
ensure_sops_recipient() {
	can_decrypt && return

	is_listed_recipient || add_recipient
	reencrypt_secrets
	can_decrypt || die "$secrets_file is still not encrypted for this host."
}

# The local clone stands in for the flake input: fetching it over SSH
# needs a GitHub key this machine only gets from the secrets themselves.
switch_system() {
	log "Switching to ${host_name}..."
	nixos-rebuild switch --flake ".#${host_name}" --sudo \
		--override-input secrets "git+file://${secrets_dir}"
}

# One stow call for all packages: stow checks every conflict before
# linking anything, so a conflict leaves the home directory untouched.
# Options, including --no-folding, come from dotfiles/.stowrc.
stow_dotfiles() {
	local package_paths=("$dotfiles_dir"/*/)
	local package_names=("${package_paths[@]%/}")

	package_names=("${package_names[@]##*/}")

	# sops-nix creates missing parent folders (like ~/.ssh) as root.
	sudo find "$HOME" -xdev -user root -type d \
		-exec chown "$USER:users" {} +

	log "Stowing dotfiles..."
	(cd "$dotfiles_dir" && stow "${package_names[@]}")
}

print_next_steps() {
	cat <<'EOF'
==> Done. Check that secrets arrived:
    ls -la ~/.ssh/nixos ~/.config/restic/password

==> Remaining manual steps (see README.md):
    - Push the hardware config: git push
    - Switch this repo to SSH:
      git remote set-url origin \
        git@github.com:Tristanlee3401/nixos_config.git
    - Log in to OneDrive for backups: rclone config
    - Place the Packet Tracer .deb in ~/Applications, then make update
EOF
}

main() {
	ensure_tools
	cd "$repo_dir"

	check_host_exists
	ensure_github_login
	clone_secrets
	copy_hardware_config
	ensure_host_key
	ensure_sops_recipient
	switch_system
	stow_dotfiles
	print_next_steps
}

main
