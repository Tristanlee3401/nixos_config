# Tools for the backup scripts in dotfiles/bin, and the environment they
# expect. The secrets themselves are listed in secrets.nix
{
  config,
  make_user_secret,
  pkgs,
  ...
}:

{
  environment = {
    systemPackages = with pkgs; [
      rclone
      restic
      rsync
    ];

    # Exported from the secret's own definition, so the path lives in one place.
    sessionVariables = {
      RESTIC_PASSWORD_FILE = config.sops.secrets.restic_password.path;
    };
  };

  sops.secrets = {
    rclone_config = make_user_secret ".config/rclone/rclone.conf" "0600";
    restic_password = make_user_secret ".config/restic/password" "0400";
  };
}
