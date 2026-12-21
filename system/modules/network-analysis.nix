# Capturing and simulating networks: Wireshark everywhere, and Cisco
# Packet Tracer where enabled. Packet Tracer is not free to download: its
# .deb must be in the Nix store first (make update adds it from
# ~/Applications), so it is off by default and a fresh install succeeds.
{
  config,
  lib,
  pkgs,
  username,
  ...
}:

let
  packet_tracer = config.packet_tracer;
in
{
  options.packet_tracer.enable = lib.mkEnableOption "Cisco Packet Tracer";

  config = {
    programs.wireshark = {
      enable = true;
      package = pkgs.wireshark;
    };

    users.users.${username} = {
      extraGroups = [ "wireshark" ];
      packages = lib.optional packet_tracer.enable pkgs.cisco-packet-tracer_9;
    };
  };
}
