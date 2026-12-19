{
  pkgs,
  username,
  ...
}:

{
  users.users.${username}.packages = with pkgs; [
    bitwarden-cli
    bitwarden-desktop
    pass
    passage
  ];
}
