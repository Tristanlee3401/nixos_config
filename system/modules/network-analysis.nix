# Capturing and simulating networks: Wireshark and Cisco Packet Tracer.
{
  pkgs,
  username,
  ...
}:

{
  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };

  users.users.${username} = {
    extraGroups = [ "wireshark" ];
    packages = [ pkgs.cisco-packet-tracer_9 ];
  };
}
