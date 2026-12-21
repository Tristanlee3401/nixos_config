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
# Public keys of the devices that may log in over OpenSSH.
PUBLIC_KEYS := dotfiles/ssh/.ssh
# On pi-nas only rsync runs under sudo without a password; files it
# writes there are owned by root.
PI_NAS_RSYNC := rsync --perms --rsync-path="sudo rsync"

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
# authorized keys over, then load them. The bashrc and keys are the user's
# own, so they skip sudo. sshd is checked before it reloads, so a bad rule
# never locks out the LAN fallback.
pi-nas:
	$(PI_NAS_RSYNC) --chmod=F755 pi-nas/bin/docker-maintain \
		$(PI_NAS):/usr/local/bin/
	$(PI_NAS_RSYNC) --chmod=F644 \
		pi-nas/systemd/docker-maintain.service \
		pi-nas/systemd/docker-maintain.timer \
		$(PI_NAS):/etc/systemd/system/
	$(PI_NAS_RSYNC) --chmod=F644 pi-nas/sshd/lan_only.conf \
		$(PI_NAS):/etc/ssh/sshd_config.d/
	rsync --perms --chmod=F644 pi-nas/bashrc $(PI_NAS):.bashrc
	cat $(PUBLIC_KEYS)/nixos.pub $(PUBLIC_KEYS)/macmini.pub \
		$(PUBLIC_KEYS)/iphone.pub | \
		ssh $(PI_NAS) "umask 077 && cat >.ssh/authorized_keys"
	ssh -t $(PI_NAS) "sudo systemctl daemon-reload && \
		sudo systemctl enable --now docker-maintain.timer && \
		sudo tailscale set --ssh && \
		sudo sshd -t && sudo systemctl reload ssh"

# The Mac mini is not NixOS either: copy its zsh files over, and let nixos
# and the iPhone (Termius) log in through macOS Remote Login.
macmini:
	rsync --perms --chmod=F644 macmini/zshrc $(MACMINI):.zshrc
	rsync --perms --chmod=F644 macmini/zprofile $(MACMINI):.zprofile
	cat $(PUBLIC_KEYS)/nixos.pub $(PUBLIC_KEYS)/iphone.pub | \
		ssh $(MACMINI) "umask 077 && cat >.ssh/authorized_keys"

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
