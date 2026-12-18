{
  config,
  username,
  ...
}:
let
  home = config.users.users.${username}.home;
in
{
  services = {
    avahi = {
      enable = true;
      nssmdns4 = true;
    };

    blueman.enable = true;
    dbus.enable = true;
    geoclue2.enable = true;
    getty.autologinUser = username;
    openssh.enable = true;

    pipewire = {
      alsa = {
        enable = true;
        support32Bit = true;
      };
      enable = true;
      pulse.enable = true;
    };

    syncthing = {
      configDir = "${home}/.config/syncthing";
      dataDir = home;
      enable = true;
      group = "users";
      openDefaultPorts = true;
      user = username;
    };

    tailscale = {
      enable = true;
      extraUpFlags = [
        "--exit-node=pi-nas"
        "--operator=${username}"
      ];
    };
  };
}
