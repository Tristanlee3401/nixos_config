.PHONY: switch update secrets fmt check clean stow unstow restow
STOW_PACKAGES := $(notdir $(wildcard dotfiles/*))
PACKET_TRACER := $(HOME)/Applications/CiscoPacketTracer_901_Ubuntu_64bit.deb
SECRETS_DIR := $(HOME)/nixos_secrets

switch:
	nixos-rebuild switch --flake . --sudo

# Packet Tracer's .deb is not free to download; add it when present.
update:
	@if [ -f "$(PACKET_TRACER)" ]; then \
		nix-store --add-fixed sha256 "$(PACKET_TRACER)"; \
	fi
	nix flake update
	nixos-rebuild switch --flake . --sudo

# Edit, push, then apply: an edit that is not pushed never reaches the
# machine, since the flake fetches nixos_secrets from GitHub.
secrets:
	cd $(SECRETS_DIR) && sops secrets.yaml && \
		git commit -am "Update secrets" && git push
	nix flake update secrets
	nixos-rebuild switch --flake . --sudo

fmt:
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
