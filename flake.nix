{
  description = "NixOS System";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    secrets = {
      url = "git+ssh://git@github.com/Tristanlee3401/nixos_secrets.git";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      treefmt-nix,
      sops-nix,
      ...
    }@inputs:
    let
      username = "tristan";
      state_version = "26.05";
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      treefmt = treefmt-nix.lib.evalModule pkgs ./treefmt.nix;
      make_host =
        host:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs username state_version;
          };
          modules = [
            sops-nix.nixosModules.sops
            (./system/hosts + "/${host}")
          ];
        };
    in
    {
      formatter.${system} = treefmt.config.build.wrapper;

      checks.${system}.formatting = treefmt.config.build.check self;

      nixosConfigurations.nixos = make_host "nixos";
      nixosConfigurations.vmtest = make_host "vmtest";
    };
}
