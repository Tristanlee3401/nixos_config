# What every machine needs, whatever else it runs: boot, locale, the user
# account and the core command-line tools.
{
  config,
  pkgs,
  username,
  ...
}:

{
  boot = {
    loader = {
      efi.canTouchEfiVariables = true;
      systemd-boot = {
        enable = true;
        # The EFI partition is small; three generations are enough to roll back.
        configurationLimit = 3;
      };
    };
  };

  i18n.defaultLocale = "en_US.UTF-8";
  time.timeZone = "Australia/Melbourne";

  environment = {
    localBinInPath = true;
    # wget reads only ~/.wgetrc unless told otherwise.
    sessionVariables.WGETRC = "$HOME/.config/wget/wgetrc";
    systemPackages = with pkgs; [
      fd
      git
      htop
      ncdu
      ripgrep
      tree
      unzip
      wget
    ];
  };

  # Users and passwords come only from this config; a switch resets
  # anything changed by hand (passwd, useradd).
  users = {
    mutableUsers = false;
    users.${username} = {
      isNormalUser = true;
      shell = pkgs.bash;
      hashedPasswordFile = config.sops.secrets."${username}_password_hash".path;
      extraGroups = [ "wheel" ];

      packages = with pkgs; [
        fastfetch
        fzf
        jq
        stow
      ];
    };
  };
}
