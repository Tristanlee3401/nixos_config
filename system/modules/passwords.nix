# Password managers: passage, and Bitwarden.
{
  pkgs,
  username,
  ...
}:

{
  users.users.${username}.packages = with pkgs; [
    bitwarden-cli
    bitwarden-desktop
    passage
  ];
}
