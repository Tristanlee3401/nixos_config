# Backups: the tools the scripts in dotfiles/bin use, the restic password,
# and a daily timer that runs backup-all.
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

  sops.secrets.restic_password = make_user_secret ".config/restic/password" "0400";

  # Runs backup-all once a day. Persistent catches up after the laptop
  # was asleep or off; ConditionACPower skips the run on battery.
  systemd.user.services.backup-all = {
    description = "Back up home and the NAS mirror to OneDrive";
    restartIfChanged = false;
    path = with pkgs; [
      bash
      openssh
      rclone
      restic
      rsync
    ];
    environment.RESTIC_PASSWORD_FILE = restic_password_file;
    script = ''
      export PATH="$HOME/.local/bin:$PATH"
      exec backup-all
    '';
    serviceConfig.Type = "oneshot";
    unitConfig.ConditionACPower = true;
  };

  systemd.user.timers.backup-all = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
      RandomizedDelaySec = "1h";
    };
  };
}
