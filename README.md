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

1. Install NixOS by following the official manual:
   https://nixos.org/manual/nixos/stable/#sec-installation
   With disk encryption, check that
   `/etc/nixos/hardware-configuration.nix` contains a
   `boot.initrd.luks.devices` line; bootstrap copies only that file.
2. On an existing machine, add the host: create
   `system/hosts/<host>/default.nix`, add
   `nixosConfigurations.<host> = mkHost "<host>";` to `flake.nix`,
   then commit and push.
3. On the new machine:

   ```bash
   nix-shell -p git --run \
     "git clone https://github.com/Tristanlee3401/nixos_config.git"
   cd nixos_config
   ./bootstrap.sh <host>
   ```

   It signs in to GitHub, clones the secrets and adds the machine's
   key. Without your GPG key, it pauses and prints three commands to
   run on a machine that has it.
4. Log in to OneDrive for backups: `rclone config` (remote name
   `onedrive`, the personal drive, not Personal Vault).

`system/hosts/vmtest` is a minimal host for testing this in a VM.
Afterwards, remove the VM's key from `nixos_secrets/.sops.yaml` and
run `sops updatekeys secrets.yaml`.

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
