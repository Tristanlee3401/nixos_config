# Getting online and reaching other machines: the local network, the
# tailnet and the VPN.
{
  pkgs,
  username,
  ...
}:

{
  networking.networkmanager = {
    enable = true;
    # Cloudflare first, Quad9 as fallback.
    insertNameservers = [
      "1.1.1.1"
      "9.9.9.9"
    ];
  };

  services = {
    # Resolves .local names, e.g. printers and the NAS.
    avahi = {
      enable = true;
      nssmdns4 = true;
    };

    tailscale = {
      enable = true;
      extraUpFlags = [
        "--exit-node=pi-nas"
        "--operator=${username}"
      ];
    };
  };

  environment.systemPackages = [ pkgs.dnsutils ];

  users.users.${username} = {
    extraGroups = [ "networkmanager" ];
    packages = [ pkgs.proton-vpn-cli ];
  };
}
