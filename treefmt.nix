let
  shell_scripts = [
    "bootstrap.sh"
    "dotfiles/bin/*"
    "dotfiles/sway/.config/sway/scripts/*"
    "pi-nas/bin/*"
    "pi-nas/deploy.sh"
    "macmini/deploy.sh"
  ];
in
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
      shellcheck.includes = shell_scripts;
      shfmt.includes = shell_scripts;
      nixfmt.options = [
        "--width=80"
      ];
    };
  };
}
