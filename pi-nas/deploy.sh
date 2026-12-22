#!/usr/bin/env bash
#
# deploy.sh - install pi-nas's files and load them.
#
# Usage: pi-nas/deploy.sh
#
# pi-nas is not NixOS: copy its script, timer, sshd rule, bashrc, git and
# SSH config and authorized keys over, build its locale, then load them.
# The bashrc, configs and keys are the user's own, so they skip sudo.

set -euo pipefail

script_dir=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
readonly script_dir

readonly host="pi-nas"
readonly dotfiles_dir="${script_dir}/../dotfiles"
readonly public_keys_dir="${dotfiles_dir}/ssh/.ssh"
readonly git_config_dir=".config/git"
readonly sshd_rule="/etc/ssh/sshd_config.d/10_lan_only.conf"

# macOS's ssh sends the Mac's locale along; pi-nas must have it built, or
# every login there warns about it.
readonly locale="en_AU.UTF-8"

# On pi-nas only rsync runs under sudo without a password; files it
# writes there are owned by root.
root_rsync() {
	rsync --perms --rsync-path="sudo rsync" "$@"
}

user_rsync() {
	rsync --perms "$@"
}

cd "$script_dir"

root_rsync --chmod=F755 bin/docker-maintain "${host}:/usr/local/bin/"
root_rsync --chmod=F644 \
	systemd/docker-maintain.service \
	systemd/docker-maintain.timer \
	"${host}:/etc/systemd/system/"
root_rsync --chmod=F644 "sshd/$(basename "$sshd_rule")" "${host}:${sshd_rule}"

user_rsync --chmod=F644 bashrc "${host}:.bashrc"
user_rsync --chmod=F600 ssh_config "${host}:.ssh/config"

# The shared git config is read from ~/.config/git; a ~/.gitconfig would
# override it, so it is removed. The path is expanded on nixos.
# shellcheck disable=SC2029
ssh "$host" "mkdir -p '${git_config_dir}' && rm -f .gitconfig"
user_rsync --chmod=F644 "${dotfiles_dir}/git/${git_config_dir}/config" \
	"${host}:${git_config_dir}/config"
user_rsync --chmod=F644 git_signing_key \
	"${host}:${git_config_dir}/signing_key"

cat "${public_keys_dir}"/{nixos,macmini,iphone}.pub |
	ssh "$host" "umask 077 && cat >.ssh/authorized_keys"

# Only missing locales are built, so later runs skip it. sshd is checked
# before it reloads, and a bad rule is removed, so it never stops sshd
# starting after a reboot. Tailscale SSH goes last: turning it on drops a
# session that came in over OpenSSH.
ssh -t "$host" "set -e
sudo systemctl daemon-reload
sudo systemctl enable --now docker-maintain.timer
sudo sed -i 's/^# *\(${locale} \)/\1/' /etc/locale.gen
sudo locale-gen --keep-existing
if ! sudo sshd -t; then
	sudo rm '${sshd_rule}'
	exit 1
fi
sudo systemctl reload ssh
sudo tailscale set --ssh"
