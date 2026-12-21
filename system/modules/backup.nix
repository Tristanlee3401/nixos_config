# Backups: the tools the scripts in dotfiles/bin use, and the restic
# password. Backups run by hand; nothing is scheduled.
{
  config,
  make_user_secret,
  pkgs,
  ...
}:

let
  # From the secret's own definition, so the path lives in one place.
  restic_password_file = config.sops.secrets.restic_password.path;
in
{
  environment = {
    systemPackages = with pkgs; [
      rclone
      restic
      rsync
    ];

    sessionVariables.RESTIC_PASSWORD_FILE = restic_password_file;
  };

  sops.secrets = {
    restic_password = make_user_secret ".config/restic/password" "0400";
  };
}
