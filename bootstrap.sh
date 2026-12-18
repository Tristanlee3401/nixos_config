#!/usr/bin/env bash
#
# bootstrap.sh - run once, after cloning this repo onto a fresh device.
#
# Installs this device's hardware config, makes the host a sops recipient
# if it is not one yet, switches to flake, and stows the dotfiles.
#
# Prerequisites (see README.md "New Device"): GPG key already imported,
# repo already cloned.

set -euo pipefail

script_path=$(realpath "${BASH_SOURCE[0]}")
repo_dir=$(dirname "$script_path")
readonly script_path repo_dir

readonly host_name="nixos"
readonly host_dir="system/hosts/${host_name}"
readonly host_ssh_private_key="/etc/ssh/ssh_host_ed25519_key"
readonly host_ssh_public_key="${host_ssh_private_key}.pub"

readonly hardware_config_source="/etc/nixos/hardware-configuration.nix"
readonly hardware_config_target="${host_dir}/hardware-configuration.nix"

readonly sops_config=".sops.yaml"
readonly secrets_file="secrets/secrets.yaml"
readonly dotfiles_dir="dotfiles"

readonly -a required_tools=(git sops ssh-to-age stow)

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
	exec nix-shell -p "${required_tools[@]}" --run "bash '$script_path'"
}

copy_hardware_config() {
	[[ -f "$hardware_config_source" ]] ||
		die "$hardware_config_source not found." \
			"Run nixos-generate-config first."

	log "Installing this device's hardware configuration..."
	cp "$hardware_config_source" "$hardware_config_target"
	git add "$hardware_config_target"
	git diff --cached --quiet ||
		git commit -m "Add ${host_name} hardware configuration"
}

# sops-nix decrypts with the SSH host key; a fresh install without
# openssh enabled has not generated one yet.
ensure_host_key() {
	[[ -f "$host_ssh_private_key" ]] && return

	log "Generating SSH host key..."
	sudo ssh-keygen -t ed25519 -N "" -f "$host_ssh_private_key"
}

host_age_key() {
	ssh-to-age <"$host_ssh_public_key"
}

is_sops_recipient() {
	grep -qF "$(host_age_key)" "$sops_config"
}

# Checking the key up front, instead of inferring it from a failed switch,
# means a failed switch always signals a real error.
ensure_sops_recipient() {
	is_sops_recipient && return

	log "This host is not a sops recipient yet. Its age key:"
	echo
	echo "    $(host_age_key)"
	echo
	echo "Add it to the 'age:' line in $sops_config, then press Enter."
	read -r

	is_sops_recipient || die "Age key not found in $sops_config."

	log "Re-encrypting $secrets_file for the new key..."
	sops updatekeys -y "$secrets_file"
	git add "$sops_config" "$secrets_file"
	git commit -m "Add ${host_name} age key"
}

switch_system() {
	log "Switching to ${host_name}..."
	sudo nixos-rebuild switch --flake ".#${host_name}"
}

# One stow call for all packages: stow checks every conflict before
# linking anything, so a conflict leaves the home directory untouched.
# Options, including --no-folding, come from dotfiles/.stowrc.
stow_dotfiles() {
	local package_paths=("$dotfiles_dir"/*/)
	local package_names=("${package_paths[@]%/}")

	package_names=("${package_names[@]##*/}")

	log "Stowing dotfiles..."
	(cd "$dotfiles_dir" && stow "${package_names[@]}")
}

print_next_steps() {
	cat <<EOF
==> Done. Verify secrets landed correctly:
    ls -la ~/.ssh/nixos ~/.config/rclone/rclone.conf

==> Remaining manual steps (see README.md):
    - git push origin master   (push the new age key + hardware config)
    - git remote set-url origin git@github.com:Tristanlee3401/nixos_config.git
    - Revoke the bootstrap PAT on GitHub
    - Place the Packet Tracer .deb if not already present
EOF
}

main() {
	ensure_tools
	cd "$repo_dir"

	copy_hardware_config
	ensure_host_key
	ensure_sops_recipient
	switch_system
	stow_dotfiles
	print_next_steps
}

main
