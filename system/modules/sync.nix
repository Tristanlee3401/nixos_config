# Continuous file sync: Syncthing between devices, Nextcloud with the NAS.
{
  config,
  pkgs,
  username,
  ...
}:

{
  services.syncthing = {
    enable = true;
    user = username;
    group = "users";
    dataDir = config.users.users.${username}.home;
    openDefaultPorts = true;
  };

  users.users.${username}.packages = [ pkgs.nextcloud-client ];
}
