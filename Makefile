.PHONY: switch update secrets pi-nas macmini format check stow
SWITCH := nixos-rebuild switch --flake . --sudo
PACKET_TRACER := $(HOME)/Applications/CiscoPacketTracer_901_Ubuntu_64bit.deb
SECRETS_DIR := $(HOME)/nixos_secrets
# sops exits with this when the file was closed without changes.
SOPS_UNCHANGED := 200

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
		{ sops secrets.yaml || [ $$? -eq $(SOPS_UNCHANGED) ]; } && \
		{ git diff --quiet || git commit -am "Update: secrets"; } && \
		git push
	nix flake update secrets
	$(SWITCH)

# Neither machine is NixOS; each has its own deploy script.
pi-nas macmini:
	./$@/deploy.sh

format:
	nix fmt

check:
	nix flake check

# Restow links new packages and drops links to files that are gone.
stow:
	cd dotfiles && stow -v -R */
