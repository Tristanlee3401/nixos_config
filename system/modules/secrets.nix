# How secrets reach this machine. Each feature declares the secrets it uses
# in its own module; list them all with: grep -rn "sops.secrets" .
{
  config,
  inputs,
  pkgs,
  username,
  ...
}:

let
  home_dir = config.users.users.${username}.home;
in
{
  # Editing secrets.yaml and adding hosts to it (see bootstrap.sh).
  environment.systemPackages = [ pkgs.sops ];

  sops = {
    defaultSopsFile = "${inputs.secrets}/secrets.yaml";
    # Decrypt with the host key bootstrap.sh ensures exists, declared here so
    # secrets do not depend on the SSH server being enabled.
    age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
    gnupg.sshKeyPaths = [ ];
    secrets."${username}_password_hash".neededForUsers = true;
  };

  # Shared with every module as an argument, like pkgs: a secret owned by
  # the user, at a path relative to their home directory.
  _module.args.make_user_secret = relative_path: mode: {
    owner = username;
    path = "${home_dir}/${relative_path}";
    inherit mode;
  };
}
