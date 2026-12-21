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
    # Tailscale's resolver first: it alone knows tailnet names (others
    # answer "no such name", and a short name then falls through to the
    # *.local.tristanlee.net wildcard, which is pi-nas). It sends the rest
    # to the tailnet's NextDNS profile. Cloudflare and Quad9 are only
    # tried if Tailscale is down.
    insertNameservers = [
      "100.100.100.100"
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
      # Applied on every start; lets this user change Tailscale's settings
      # without sudo.
      extraSetFlags = [ "--operator=${username}" ];
    };
  };

  environment.systemPackages = [ pkgs.dnsutils ];

  users.users.${username} = {
    extraGroups = [ "networkmanager" ];
    packages = [ pkgs.proton-vpn-cli ];
  };
}
