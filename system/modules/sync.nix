# Continuous file sync between devices with Syncthing; the bar shows its
# state through syncthing-status, which asks Syncthing's API with curl.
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

  users.users.${username}.packages = [ pkgs.curl ];
}
