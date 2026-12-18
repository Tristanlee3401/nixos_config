{
  pkgs,
  username,
  ...
}:

{
  programs.firefox.enable = true;

  users.users.${username}.packages = [ pkgs.chromium ];
}
