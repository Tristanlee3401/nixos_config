# Images, video and music: GIMP, mpv and Spotify.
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
