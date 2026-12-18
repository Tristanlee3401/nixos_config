{
  pkgs,
  username,
  ...
}:

{
  users.users.${username}.packages = with pkgs; [
    gimp
    mpv
    spotify
  ];
}
