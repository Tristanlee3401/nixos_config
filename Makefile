.PHONY: switch update secrets format check clean stow unstow restow
STOW_PACKAGES := $(notdir $(wildcard dotfiles/*))
PACKET_TRACER := $(HOME)/Applications/CiscoPacketTracer_901_Ubuntu_64bit.deb
SECRETS_DIR := $(HOME)/nixos_secrets
SWITCH := nixos-rebuild switch --flake . --sudo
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
		{ sops secrets.yaml || [ $$? -eq $(SOPS_UNCHANGED) ]; }
	cd $(SECRETS_DIR) && \
		{ git diff --quiet || git commit -am "Update: secrets"; } && \
		git push
	nix flake update secrets
	$(SWITCH)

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
