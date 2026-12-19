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

## Using this config

Secrets come from a private repo, so this flake does not build as is.
To adapt it: create your own `nixos_secrets` with a `secrets.yaml`
holding the same keys, point the `secrets` input in `flake.nix` at
it, and replace `username`, the hosts and the public keys with yours.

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

Secrets are encrypted with sops in `nixos_secrets`, to post-quantum age
keys only:

| Key       | Where                                  | Used for              |
| --------- | -------------------------------------- | --------------------- |
| Admin key | `~/.config/sops/age/admin.key.age`     | Editing, adding hosts |
| Host key  | `/var/lib/sops-nix/age_key` (root)     | Decrypting at boot    |

The admin key is locked with a passphrase; `sops` asks for it when it
needs the key. Each machine makes its own host key, which never leaves
it. Each module declares the secrets it uses, next to the feature that
needs them. To list them all:

```bash
grep -rn "sops.secrets" system/modules
```

To change a secret, edit, push, then update the input and switch. A
change that is not pushed never reaches the machine:

```bash
cd ~/nixos_secrets
sops secrets.yaml
git commit -am "Update secrets" && git push
cd ~/nixos_config
nix flake update secrets && make switch
```

`make switch` evaluates as you and only activates with sudo, so the
private repo is fetched with your own SSH key.

## Passwords

Passwords live in `passage`, which encrypts with the same admin key.
The store is `~/.passage/store`, pushed to the private `passage_store`
repo:

```bash
passage show <name>        # asks for the admin passphrase
passage show -c <name>     # copy to the clipboard instead
passage insert <name>
passage git push
```

## SSH keys

One ED25519 key per device, generated on that device; its private key
never leaves it. Public keys live in `dotfiles/ssh/.ssh/<device>.pub`,
with the comment `tristan@<device>`. `system/modules/ssh.nix` lists
which of them may log in; logins are key-only, without root, and only
over Tailscale.

## Recovery

If this laptop is lost, everything comes back from these copies:

| What            | Copies                                         |
| --------------- | ---------------------------------------------- |
| Admin key       | NAS `~/keys/`, OneDrive `keys/` (passphrased)  |
| Its passphrase  | Memory only                                    |
| Secrets         | Private `nixos_secrets` repo                   |
| Passwords       | Private `passage_store` repo                   |
| Files in `~`    | restic on OneDrive (password in passage)       |

## New machine

`bootstrap.sh` still adds an SSH-derived key, which sops-nix no longer
uses; it is being replaced. Until then, set up a machine by hand:

1. Install NixOS by following the official manual:
   https://nixos.org/manual/nixos/stable/#sec-installation
2. On an existing machine, add the host: create
   `system/hosts/<host>/default.nix`, add
   `nixosConfigurations.<host> = mkHost "<host>";` to `flake.nix`,
   then commit and push.
3. On the new machine, make its host key and print the public half:

   ```bash
   sudo mkdir -p /var/lib/sops-nix
   nix-shell -p age --run "sudo sh -c 'umask 077 &&
     age-keygen -pq -o /var/lib/sops-nix/age_key'"
   nix-shell -p age --run \
     "sudo age-keygen -y /var/lib/sops-nix/age_key" > host.pub
   ```

4. On a machine with the admin key, append `host.pub` to the `age:`
   line of `nixos_secrets/.sops.yaml`, run `sops updatekeys
   secrets.yaml`, then commit and push.
5. On the new machine, clone both repos (`gh auth login` first, since
   it has no SSH key yet), copy its hardware configuration into
   `system/hosts/<host>/`, and switch:

   ```bash
   nixos-rebuild switch --flake .#<host> --sudo \
     --override-input secrets "git+file://$HOME/nixos_secrets"
   make stow
   ```

6. Log in to OneDrive for backups: `rclone config` (remote name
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
| Post-quantum age keys     | Copied ciphertext stays safe from future attack. |
| Host keys made on host    | No machine's private key is ever copied.         |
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
failed to load age identities
```

sops cannot find the admin key. Check that
`~/.config/sops/age/admin.key.age` exists; restore it from the NAS or
OneDrive if not.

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
