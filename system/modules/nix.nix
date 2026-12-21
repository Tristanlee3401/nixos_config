# Nix itself: flakes, weekly garbage collection and unfree packages.
{
  username,
  ...
}:

{
  nix = {
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };

    settings = {
      auto-optimise-store = true;
      experimental-features = [
        "flakes"
        "nix-command"
      ];
      # Lets this user pass extra substituters and build options without sudo.
      trusted-users = [
        "root"
        username
      ];
    };
  };

  nixpkgs.config.allowUnfree = true;
}
