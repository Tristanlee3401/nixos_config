{
  projectRootFile = "flake.nix";
  programs = {
    nixfmt.enable = true;
    shellcheck.enable = true;
    shfmt = {
      enable = true;
      indent_size = 0;
    };
  };
  settings = {
    global.excludes = [
      "hardware-configuration.nix"
    ];

    formatter = {
      shellcheck.includes = [
        "dotfiles/bin/*"
        "hosts/pi-nas/bin/*"
        "bootstrap.sh"
        "dotfiles/sway/.config/sway/scripts/*"
      ];
      shfmt.includes = [
        "dotfiles/bin/*"
        "hosts/pi-nas/bin/*"
        "bootstrap.sh"
        "dotfiles/sway/.config/sway/scripts/*"
      ];
      nixfmt.options = [
        "--width=80"
      ];
    };
  };
}
