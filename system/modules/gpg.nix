# GnuPG with a terminal pinentry; sops, pass and git signing rely on it.
{
  pkgs,
  username,
  ...
}:

{
  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-tty;
  };

  # The agent only references pinentry by store path; installing it keeps
  # pinentry-tty callable by name, e.g. from gpg-agent.conf in dotfiles.
  users.users.${username}.packages = [ pkgs.pinentry-tty ];
}
