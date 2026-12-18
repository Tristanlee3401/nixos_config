.PHONY: switch update fmt check clean stow unstow restow
STOW_PACKAGES := $(notdir $(wildcard dotfiles/*))
PACKET_TRACER := $(HOME)/Applications/CiscoPacketTracer_901_Ubuntu_64bit.deb

switch:
	sudo nixos-rebuild switch --flake .

update:
	-nix-store --add-fixed sha256 $(PACKET_TRACER)
	nix flake update
	sudo nixos-rebuild switch --flake .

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
