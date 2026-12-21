# Chinese input through fcitx5, using its native Wayland frontend.
{
  pkgs,
  ...
}:

{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      addons = with pkgs; [
        fcitx5-gtk
        fcitx5-rime
        qt6Packages.fcitx5-chinese-addons
        rime-data
      ];
    };
  };
}
