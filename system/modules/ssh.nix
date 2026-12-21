# SSH in both directions: Tailscale SSH for logins from other devices, and
# this machine's own key for reaching GitHub, the Mac mini and pi-nas's
# LAN fallback.
#
# Tailscale SSH replaces an OpenSSH server: who may log in is set in the
# tailnet policy file (tag:admin devices, as user tristan), not by keys.
{
  config,
  make_user_secret,
  ...
}:

{
  assertions = [
    {
      assertion = config.services.tailscale.enable;
      message = "ssh.nix serves logins through Tailscale SSH: import networking.nix.";
    }
  ];

  services.tailscale.extraSetFlags = [ "--ssh" ];

  sops.secrets.ssh_nixos_private_key = make_user_secret ".ssh/nixos" "0600";
}
