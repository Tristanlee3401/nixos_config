# Continuous file sync between devices with Syncthing.
{
  config,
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
}
