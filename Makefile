.PHONY: switch update secrets pi-nas macmini format check clean stow unstow \
	restow
STOW_PACKAGES := $(notdir $(wildcard dotfiles/*))
PACKET_TRACER := $(HOME)/Applications/CiscoPacketTracer_901_Ubuntu_64bit.deb
SECRETS_DIR := $(HOME)/nixos_secrets
SWITCH := nixos-rebuild switch --flake . --sudo
# sops exits with this when the file was closed without changes.
SOPS_UNCHANGED := 200
PI_NAS := pi-nas
MACMINI := macmini
# Where each device's public key lives; the targets below pick which of
# them may log in over OpenSSH.
PUBLIC_KEYS_DIR := dotfiles/ssh/.ssh
PI_NAS_SSHD_RULE := /etc/ssh/sshd_config.d/10_lan_only.conf
MACMINI_SSHD_RULE := /etc/ssh/sshd_config.d/01_key_only.conf
# On pi-nas only rsync runs under sudo without a password; files it
# writes there are owned by root.
PI_NAS_RSYNC := rsync --perms --rsync-path="sudo rsync"
# macOS's ssh sends the Mac's locale along; pi-nas must have it built, or
# every login there warns about it.
PI_NAS_LOCALE := en_AU.UTF-8

switch:
	$(SWITCH)

# Packet Tracer's .deb is not free to download; add it when present.
update:
	@if [ -f "$(PACKET_TRACER)" ]; then \
		nix-store --add-fixed sha256 "$(PACKET_TRACER)"; \
	fi
	nix flake update
	$(SWITCH)

# Edit, push, then apply: an edit that is not pushed never reaches the
# machine, since the flake fetches nixos_secrets from GitHub. Closing sops
# without changes is not an error: the rest of the steps change nothing.
secrets:
	cd $(SECRETS_DIR) && \
		{ sops secrets.yaml || [ $$? -eq $(SOPS_UNCHANGED) ]; }
	cd $(SECRETS_DIR) && \
		{ git diff --quiet || git commit -am "Update: secrets"; } && \
		git push
	nix flake update secrets
	$(SWITCH)

# pi-nas is not NixOS: copy its script, timer, bashrc, sshd rule and
# authorized keys over, build its locale, then load them. The bashrc and
# keys are the user's own, so they skip sudo. Only missing locales are
# built, so later runs skip it. sshd is checked before it reloads, and a bad
# rule is removed, so it never stops sshd starting after a reboot.
# Tailscale SSH goes last: turning it on drops a session that came in
# over OpenSSH.
pi-nas:
	$(PI_NAS_RSYNC) --chmod=F755 pi-nas/bin/docker-maintain \
		$(PI_NAS):/usr/local/bin/
	$(PI_NAS_RSYNC) --chmod=F644 \
		pi-nas/systemd/docker-maintain.service \
		pi-nas/systemd/docker-maintain.timer \
		$(PI_NAS):/etc/systemd/system/
	$(PI_NAS_RSYNC) --chmod=F644 pi-nas/sshd/10_lan_only.conf \
		$(PI_NAS):$(PI_NAS_SSHD_RULE)
	rsync --perms --chmod=F644 pi-nas/bashrc $(PI_NAS):.bashrc
	rsync --perms --chmod=F644 pi-nas/git_config $(PI_NAS):.gitconfig
	rsync --perms --chmod=F600 pi-nas/ssh_config $(PI_NAS):.ssh/config
	cat $(PUBLIC_KEYS_DIR)/nixos.pub $(PUBLIC_KEYS_DIR)/macmini.pub \
		$(PUBLIC_KEYS_DIR)/iphone.pub | \
		ssh $(PI_NAS) "umask 077 && cat >.ssh/authorized_keys"
	ssh -t $(PI_NAS) "sudo systemctl daemon-reload && \
		sudo systemctl enable --now docker-maintain.timer && \
		sudo sed -i 's/^# *\($(PI_NAS_LOCALE) \)/\1/' /etc/locale.gen && \
		sudo locale-gen --keep-existing && \
		{ sudo sshd -t || { sudo rm $(PI_NAS_SSHD_RULE); false; }; } && \
		sudo systemctl reload ssh && \
		sudo tailscale set --ssh"

# The Mac mini is not NixOS either: copy its zsh files and SSH config over,
# and let nixos and the iPhone (Termius) log in through macOS Remote Login,
# by key only.
# Its sudo asks for a password, so the sshd rule goes to the home folder
# first and is moved into place over an interactive session. macOS starts
# sshd for each login, so the rule needs no reload; a bad one is removed,
# so it never stops the next login.
macmini:
	rsync --perms --chmod=F644 macmini/zshrc $(MACMINI):.zshrc
	rsync --perms --chmod=F644 macmini/zprofile $(MACMINI):.zprofile
	rsync --perms --chmod=F644 macmini/git_config $(MACMINI):.gitconfig
	rsync --perms --chmod=F644 macmini/ssh_config $(MACMINI):.ssh/config
	cat $(PUBLIC_KEYS_DIR)/nixos.pub $(PUBLIC_KEYS_DIR)/iphone.pub | \
		ssh $(MACMINI) "umask 077 && cat >.ssh/authorized_keys"
	rsync --perms --chmod=F644 macmini/sshd/$(notdir $(MACMINI_SSHD_RULE)) \
		$(MACMINI):
	ssh -t $(MACMINI) "sudo install -m 644 -o root -g wheel \
		$(notdir $(MACMINI_SSHD_RULE)) $(MACMINI_SSHD_RULE) && \
		rm $(notdir $(MACMINI_SSHD_RULE)) && \
		{ sudo sshd -t || { sudo rm $(MACMINI_SSHD_RULE); false; }; }"

format:
	nix fmt

check:
	nix flake check

clean:
	rm -f result result-*

stow:
	cd dotfiles && stow -v $(STOW_PACKAGES)

unstow:
	cd dotfiles && stow -v -D $(STOW_PACKAGES)

restow:
	cd dotfiles && stow -v -R $(STOW_PACKAGES)
