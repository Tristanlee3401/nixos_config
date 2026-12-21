# SSH in both directions: the server for logins from other devices over
# Tailscale, and this machine's own key for reaching the NAS and GitHub.
{
  config,
  make_user_secret,
  username,
  ...
}:

{
  # Port 22 is open only on tailscale0, so without Tailscale nobody can log in.
  assertions = [
    {
      assertion = config.services.tailscale.enable;
      message = "ssh.nix accepts logins only over Tailscale: import networking.nix.";
    }
  ];

  services.openssh = {
    enable = true;
    openFirewall = false;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 22 ];

  # Devices allowed to log in here; only their public keys live in the repo.
  users.users.${username}.openssh.authorizedKeys.keyFiles = [
    ../../dotfiles/ssh/.ssh/iphone.pub
    ../../dotfiles/ssh/.ssh/macmini.pub
  ];

  sops.secrets.ssh_nixos_private_key = make_user_secret ".ssh/nixos" "0600";
}
