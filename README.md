# nixos_config

Declarative NixOS configuration, with dotfiles managed by GNU Stow.

## Layout

| Path             | Holds                                    | Applied by     |
| ---------------- | ---------------------------------------- | -------------- |
| `system/modules` | System state: one module per feature     | `make switch`  |
| `system/hosts`   | Per-machine settings and hardware config | `make switch`  |
| `dotfiles`       | Configs and scripts, one package per app | `make stow`    |
| `pi-nas`         | NAS (not NixOS): script, timer, SSH      | `make pi-nas`  |
| `macmini`        | Mac mini: zsh files and SSH              | `make macmini` |

Each module holds everything its feature needs: settings, packages,
groups and secrets. Removing its line from `default.nix` removes exactly
that feature.

Secrets live in a private repo, `nixos_secrets`, fetched as a flake
input, so this flake does not build as is. To adapt it, create your own
`nixos_secrets`, point the `secrets` input at it, and replace
`username`, the hosts and the public keys with yours.

## Daily use

```bash
make switch     # apply system changes
make update     # update flake inputs, then switch
make secrets    # edit secrets, push, then switch
make pi-nas     # install the NAS script, timer, bashrc, locale and SSH
make macmini    # install the Mac mini's zsh files, SSH config and keys
make format     # format Nix and shell files
make check      # check formatting and evaluate the flake
make stow       # link dotfiles into ~
```

Dotfiles are symlinks, so edits in `dotfiles/` apply at once. Stow
options, including `--no-folding`, live in `dotfiles/.stowrc`.

Roll back a bad switch with `sudo nixos-rebuild switch --rollback`.

## Secrets and passwords

Secrets are encrypted with sops to post-quantum age keys only:

| Key       | Where                                  | Used for              |
| --------- | -------------------------------------- | --------------------- |
| Admin key | `~/.config/sops/age/admin.key.age`     | Editing, adding hosts |
| Host key  | `/var/lib/sops-nix/age_key` (root)     | Decrypting at boot    |

The admin key is locked with a passphrase. Each machine makes its own
host key, which never leaves it. Passwords live in `passage`, encrypted
with the same admin key and pushed to the private `passage_store` repo.

## SSH

Logins into nixos and pi-nas go through Tailscale SSH: the tailnet policy
file decides who may log in, and only `tag:admin` devices (nixos, the Mac
mini, the iPhone) may, as `tristan`. Set the policy and tags in the
Tailscale admin console before `make switch` or `make pi-nas` turn it on.
The SSH rule's action must be `accept`, not `check`: `check` asks for a
browser login every 12 hours, which `server-backup` cannot answer.

OpenSSH stays where Tailscale SSH cannot: the Mac mini (Tailscale.app
cannot serve it; macOS Remote Login instead), GitHub, and pi-nas's
fallback on the home LAN (`ssh pi-nas.local`) for when Tailscale is down.
Those use one ED25519 key per device, made on that device, with public
keys in `dotfiles/ssh/.ssh/<device>.pub`; `make pi-nas` and
`make macmini` install them as each machine's `authorized_keys`,
replacing any key already there. Both take keys only, never passwords;
pi-nas's fallback also only from the home LAN.

## Backups

Backups run by hand; nothing is scheduled. `restic-backup` takes a
restic snapshot on OneDrive, each target in its own repository, and
thins out old snapshots:

```bash
restic-backup home                     # ~
server-backup && restic-backup server  # the NAS
```

`server-backup` first copies the NAS to `~/server-backup`, stopping its
services for a consistent copy.

## Recovery

| What           | Copies                                         |
| -------------- | ---------------------------------------------- |
| Admin key      | NAS `~/keys/`, OneDrive `keys/` (passphrased)  |
| Its passphrase | Memory only                                    |
| Secrets        | Private `nixos_secrets` repo                   |
| Passwords      | Private `passage_store` repo                   |
| Files in `~`   | restic on OneDrive (password in passage)       |

## New machine

1. Install NixOS by following the official manual.
2. On an existing machine, create `system/hosts/<host>/default.nix`,
   add `nixosConfigurations.<host> = make_host "<host>";` to `flake.nix`,
   then commit and push.
3. On the new machine:

   ```bash
   nix-shell -p git --run \
     "git clone https://github.com/Tristanlee3401/nixos_config.git"
   cd nixos_config && ./bootstrap.sh <host>
   ```

   It makes the machine's host key and adds it to the secrets. Without
   the admin key there, it pauses and prints what to run elsewhere.
4. Log in to OneDrive for backups: `rclone config` (remote `onedrive`,
   the personal drive, not Personal Vault).

`bootstrap.sh` is untested since the move to post-quantum keys; test it
with the minimal `vmtest` host in a VM, then remove the VM's key from
`nixos_secrets/.sops.yaml` and run `sops updatekeys secrets.yaml`.

## Design decisions

| Decision                  | Reason                                           |
| ------------------------- | ------------------------------------------------ |
| Stow, not home-manager    | Raw configs, editable live, no rebuild loop.     |
| One module per feature    | A feature is added, read or removed as one unit. |
| Secrets in a private repo | The public repo holds no ciphertext to harvest.  |
| Post-quantum age keys     | Copied ciphertext stays safe from future attack. |
| Host keys made on host    | No machine's private key is ever copied.         |
| `nixos-rebuild --sudo`    | Evaluates as you, so your SSH key fetches.       |

## Troubleshooting

`error: path '...' does not exist`: flakes only see files tracked by
git. Run `git add` on new files.

`Permission denied (publickey)` while fetching `nixos_secrets`: use
`make switch`, not `sudo nixos-rebuild`.

`failed to load age identities`: the admin key is missing. Restore
`admin.key.age` from the NAS or OneDrive.

Packet Tracer is not free to download, so it is off by default. Put
its `.deb` in `~/Applications`, run `make update`, then set
`packet_tracer.enable = true;` in the host.

## License

See `LICENSE`.
