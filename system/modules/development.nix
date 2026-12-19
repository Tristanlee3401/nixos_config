# Building software and editing code: compilers, language servers,
# linters and the editors themselves.
{
  pkgs,
  username,
  ...
}:

{
  programs = {
    # Loads per-project environments from .envrc on cd.
    direnv.enable = true;
    # Lets prebuilt binaries (npm, pip, language servers) find a loader.
    nix-ld.enable = true;
  };

  environment.systemPackages = with pkgs; [
    neovim
    vim-full
  ];

  users.users.${username}.packages = with pkgs; [
    # Toolchains
    claude-code
    gcc
    gh
    gnumake
    nodejs
  ];
}
