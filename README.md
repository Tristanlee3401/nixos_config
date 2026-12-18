# nixos_config

Declarative NixOS configuration, with dotfiles managed by GNU Stow.

## Layout

| Path             | Holds                                              | Applied by    |
| ---------------- | -------------------------------------------------- | ------------- |
| `system/modules` | System state: one module per feature               | `make switch` |
| `system/hosts`   | Per-machine settings and hardware configuration    | `make switch` |
| `dotfiles`       | App configs and scripts, one Stow package per app  | `make stow`   |
| `secrets`        | `secrets.yaml`, encrypted with sops                | `make switch` |
| `hosts/pi-nas`   | Docker compose and systemd units for the NAS       | by hand       |

Each module in `system/modules` holds everything its feature needs:
settings, packages, groups and secrets. Removing its line from
`default.nix` removes exactly that feature.

## New machine

Prerequisites: NixOS with flakes enabled, and your GPG key imported
(needed to re-encrypt secrets for the new host).

```bash
git clone https://github.com/Tristanlee3401/nixos_config.git
cd nixos_config
./bootstrap.sh
```

`bootstrap.sh` copies this machine's hardware configuration, generates an
SSH host key if there is none, asks you to add the host's age key to
`.sops.yaml` if it is new, switches to the flake and stows the dotfiles.

## Daily use

```bash
make switch     # apply system changes
make update     # update flake inputs, then switch
make fmt        # format Nix and shell files
make check      # lint, format check and evaluate
make stow       # link dotfiles into ~
```

Dotfiles are symlinks, so edits in `dotfiles/` apply immediately, with no
rebuild.

## Secrets

Secrets are decrypted at activation with the machine's SSH host key. Each
module declares the secrets it uses, next to the feature that needs them.
To list them all:

```bash
grep -rn "sops.secrets" system/modules
```

Edit secrets with `sops secrets/secrets.yaml`.

## Adding a host

1. Create `system/hosts/<name>/` with a `default.nix`.
2. Add `nixosConfigurations.<name>` to `flake.nix`.
3. Run `./bootstrap.sh` on the new machine.

## Design decisions

| Decision                  | Reason                                             |
| ------------------------- | -------------------------------------------------- |
| Stow, not home-manager    | Raw configs, editable live, no rebuild loop.       |
| One module per feature    | A feature is added, read or removed as one unit.   |
| Secrets in their modules  | Deleting a feature also deletes its secrets.       |
| sops-nix with host keys   | Encrypted in the repo; no extra key to carry.      |
| Stow with `--no-folding`  | Secrets written into `~/.ssh` stay out of the repo. |

## Troubleshooting

```text
error: path '...' does not exist
```

Flakes only see files tracked by git. Run `git add` on new files, then
`make switch`.

```text
Permission denied while stowing
```

sops may have created the directory as root:
`sudo chown tristan:users ~/.config/aerc`, then `make stow`.

```text
lazy-lock.json keeps changing
```

Commit it to pin plugin versions, or add it to
`dotfiles/nvim/.config/nvim/.gitignore`.

## License

See `LICENSE`.
