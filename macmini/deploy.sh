#!/usr/bin/env bash
#
# deploy.sh - install the Mac mini's files and SSH login rule.
#
# Usage: macmini/deploy.sh
#
# The Mac mini is not NixOS: copy its zsh files, git and SSH config over,
# and let nixos and the iPhone (Termius) log in through macOS Remote
# Login, by key only.

set -euo pipefail

script_dir=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
readonly script_dir

readonly host="macmini"
readonly dotfiles_dir="${script_dir}/../dotfiles"
readonly public_keys_dir="${dotfiles_dir}/ssh/.ssh"
readonly git_config_dir=".config/git"
readonly sshd_rule="/etc/ssh/sshd_config.d/01_key_only.conf"
sshd_rule_name=$(basename "$sshd_rule")
readonly sshd_rule_name

cd "$script_dir"

rsync --perms --chmod=F644 zshrc "${host}:.zshrc"
rsync --perms --chmod=F644 zprofile "${host}:.zprofile"

# The shared git config is read from ~/.config/git; a ~/.gitconfig would
# override it, so it is removed. The path is expanded on nixos.
# shellcheck disable=SC2029
ssh "$host" "mkdir -p '${git_config_dir}' && rm -f .gitconfig"
rsync --perms --chmod=F644 "${dotfiles_dir}/git/${git_config_dir}/config" \
	"${host}:${git_config_dir}/config"
rsync --perms --chmod=F644 git_signing_key \
	"${host}:${git_config_dir}/signing_key"

rsync --perms --chmod=F600 ssh_config "${host}:.ssh/config"

cat "${public_keys_dir}"/{nixos,iphone}.pub |
	ssh "$host" "umask 077 && cat >.ssh/authorized_keys"

# Its sudo asks for a password, so the sshd rule goes to the home folder
# first and is moved into place over an interactive session. macOS starts
# sshd for each login, so the rule needs no reload; a bad one is removed,
# so it never stops the next login.
rsync --perms --chmod=F644 "sshd/${sshd_rule_name}" "${host}:"
ssh -t "$host" "set -e
sudo install -m 644 -o root -g wheel '${sshd_rule_name}' '${sshd_rule}'
rm '${sshd_rule_name}'
if ! sudo sshd -t; then
	sudo rm '${sshd_rule}'
	exit 1
fi"
