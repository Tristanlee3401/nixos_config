# Building software and editing code: editors, compilers and developer
# tools.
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
    claude-code
    go
    gcc
    gh
    gnumake
    nodejs
  ];
}
