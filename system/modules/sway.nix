# The desktop: Sway, its login, fonts and the Wayland utilities the
# scripts in dotfiles/sway depend on.
{
  make_user_secret,
  pkgs,
  username,
  ...
}:

{
  programs.sway = {
    enable = true;
    # Only what the sway config and its scripts call; foot comes from
    # terminal.nix, and grimshot brings its own grim.
    extraPackages = with pkgs; [
      brightnessctl # brightness keys and the bar
      pulseaudio # pactl, for the volume keys
      swayidle # locking, and toggle_idle
      swaylock # the screen locker
      wmenu # the launcher and snip
    ];
  };

  # Logs straight in on the console; the session starts from there.
  services.getty.autologinUser = username;

  # Text snippets picked by the snip script (wmenu).
  sops.secrets.snippets = make_user_secret ".config/snippets/snippets" "0400";

  # Lets apps ask for the current location, e.g. for night-light timing.
  services.geoclue2.enable = true;

  fonts.packages = with pkgs; [
    nerd-fonts.blex-mono
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];

  users.users.${username} = {
    extraGroups = [ "video" ];
    packages = with pkgs; [
      sway-contrib.grimshot
      wl-clipboard
    ];
  };
}
