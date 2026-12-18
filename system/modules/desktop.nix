{
  pkgs,
  ...
}:

{
  fonts.packages = with pkgs; [
    noto-fonts
    nerd-fonts.blex-mono
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];

  hardware.bluetooth.enable = true;

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.waylandFrontend = true;
    fcitx5.addons = with pkgs; [
      qt6Packages.fcitx5-chinese-addons
      fcitx5-rime
      rime-data
      fcitx5-gtk
    ];
  };

  programs = {
    direnv.enable = true;
    nix-ld.enable = true;
    firefox.enable = true;
    gnupg.agent = {
      enable = true;
      pinentryPackage = pkgs.pinentry-tty;
    };
    obs-studio = {
      enable = true;
      enableVirtualCamera = true;
      plugins = with pkgs.obs-studio-plugins; [
        wlrobs
        obs-pipewire-audio-capture
      ];
    };
    sway.enable = true;
    virt-manager.enable = true;
    wireshark.enable = true;
    xfconf.enable = true;
  };

  security = {
    polkit.enable = true;
    rtkit.enable = true;
  };

  virtualisation = {
    libvirtd.enable = true;
    spiceUSBRedirection.enable = true;
  };

  xdg.portal = {
    enable = true;
    wlr = {
      enable = true;
      settings.screencast = {
        chooser_type = "simple";
        chooser_cmd = "${pkgs.slurp}/bin/slurp -f %o -or";
      };
    };
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };
}
