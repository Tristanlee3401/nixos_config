# nixos_config

Declarative NixOS configuration, with dotfiles managed by GNU Stow.

## Layout

| Path             | Holds                                     | Applied by    |
| ---------------- | ----------------------------------------- | ------------- |
| `system/modules` | System state: one module per feature      | `make switch` |
| `system/hosts`   | Per-machine settings and hardware config  | `make switch` |
| `dotfiles`       | Configs and scripts, one package per app  | `make stow`   |
| `hosts/pi-nas`   | NAS (not NixOS): compose, systemd units   | by hand       |

Each module in `system/modules` holds everything its feature needs:
settings, packages, groups and secrets. Removing its line from
`default.nix` removes exactly that feature.

Secrets are not in this repo. They live in a private repo,
`nixos_secrets`, which `flake.nix` fetches as an input.

## Daily use

```bash
make switch     # apply system changes
make update     # update flake inputs, then switch
make fmt        # format Nix and shell files
make check      # check formatting and evaluate the flake
make stow       # link dotfiles into ~
```

Dotfiles are symlinks, so edits in `dotfiles/` apply immediately, with no
rebuild. Stow options, including `--no-folding`, live in
`dotfiles/.stowrc`.

If a switch breaks something, roll back to the previous generation:

```bash
sudo nixos-rebuild switch --rollback
```

## Secrets

Secrets are encrypted with sops in `nixos_secrets`. Each machine decrypts
them at activation with its SSH host key; your GPG key edits them and
adds new machines. Each module declares the secrets it uses, next to the
feature that needs them. To list them all:

```bash
grep -rn "sops.secrets" system/modules
```

To change a secret:

```bash
cd ~/nixos_secrets
sops secrets.yaml
git commit -am "Update secrets" && git push
cd ~/nixos_config
nix flake update secrets && make switch
```

`make switch` evaluates as you and only activates with sudo, so the
private repo is fetched with your own SSH key.

## SSH keys

One ED25519 key per device, generated on that device; its private key
never leaves it. Public keys live in `dotfiles/ssh/.ssh/<device>.pub`,
with the comment `tristan@<device>`. `system/modules/ssh.nix` lists
which of them may log in; logins are key-only, without root, and only
over Tailscale.

## New machine

`bootstrap.sh` is a draft: it is untested and predates the private
secrets repo. Until it is updated, follow these steps.

1. Install NixOS, with disk encryption and flakes enabled.
2. Sign in to GitHub over HTTPS and clone both repos:

   ```bash
   nix shell nixpkgs#gh -c gh auth login
   nix shell nixpkgs#gh -c gh repo clone Tristanlee3401/nixos_config
   nix shell nixpkgs#gh -c gh repo clone Tristanlee3401/nixos_secrets
   ```

3. Create `system/hosts/<host>/` with a `default.nix`, copy
   `/etc/nixos/hardware-configuration.nix` into it, and add
   `nixosConfigurations.<host>` to `flake.nix`.
4. Print the machine's age key:

   ```bash
   nix shell nixpkgs#ssh-to-age -c \
     ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub
   ```

5. In `~/nixos_secrets`, add that key to the `age:` line of `.sops.yaml`
   (a comma-separated list), then re-encrypt and push. This needs your
   GPG key; without it, do this step on a machine that has it.

   ```bash
   sops updatekeys secrets.yaml
   git commit -am "Add <host>" && git push
   ```

6. Switch, using the local secrets clone, since the new machine has no
   GitHub SSH key yet:

   ```bash
   cd ~/nixos_config
   nixos-rebuild switch --flake .#<host> --sudo \
     --override-input secrets "path:$HOME/nixos_secrets"
   make stow
   ```

## Design decisions

| Decision                  | Reason                                           |
| ------------------------- | ------------------------------------------------ |
| Stow, not home-manager    | Raw configs, editable live, no rebuild loop.     |
| One module per feature    | A feature is added, read or removed as one unit. |
| Secrets in their modules  | Deleting a feature also deletes its secrets.     |
| Secrets in a private repo | The public repo holds no ciphertext to harvest.  |
| sops-nix with host keys   | Host keys decrypt; one GPG key re-encrypts.      |
| Stow with `--no-folding`  | Files sops writes to `~/.ssh` stay out of repo.  |

## Troubleshooting

```text
error: path '...' does not exist
```

Flakes only see files tracked by git. Run `git add` on new files, then
`make switch`.

```text
Permission denied (publickey) while fetching nixos_secrets
```

The private repo is fetched with your SSH key. Do not run
`sudo nixos-rebuild`: use `make switch`, which passes `--sudo` instead.

```text
Permission denied while stowing
```

sops may have created the directory as root. Take it back, then stow:
`sudo chown -R "$USER:users" <dir>`, then `make stow`.

```text
lazy-lock.json keeps changing
```

It pins plugin versions: commit it after updating plugins.

### Packet Tracer fails to build

Packet Tracer is proprietary and not in this repo. Download the `.deb`
from Cisco into `~/Applications`, then run `make update`, which adds it
to the Nix store.

## License

See `LICENSE`.
