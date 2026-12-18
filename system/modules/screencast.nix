# Screen capture for any app (OBS, browser, video calls) through the
# wlroots portal. Declared here rather than left to program.sway, so
# capture keeps working if the compositor changes.
{
  pkgs,
  ...
}:

{
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    wlr = {
      enable = true;
      # The portal runs as a service without the user's PATH, so the picker
      # is referenced by its store path.
      settings.screencast = {
        chooser_type = "simple";
        chooser_cmd = "${pkgs.slurp}/bin/slurp -f %o -or";
      };
    };
  };
}
