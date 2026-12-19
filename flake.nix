{
  description = "NixOS System";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    determinate = {
      url = "github:DeterminateSystems/determinate";
      inputs.nixpkgs.follows = "nixpkgs";
    };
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
      determinate,
      nixpkgs,
      treefmt-nix,
      sops-nix,
      ...
    }@inputs:
    let
      username = "tristan";
      stateVersion = "26.05";
      eachSystem = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
      ];
      pkgsFor = system: nixpkgs.legacyPackages.${system};
      inherit (treefmt-nix.lib) evalModule;
      treefmtFor = system: evalModule (pkgsFor system) ./treefmt.nix;
      mkHost =
        host:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs username stateVersion;
          };
          modules = [
            determinate.nixosModules.default
            sops-nix.nixosModules.sops
            (./system/hosts + "/${host}")
          ];
        };
    in
    {
      formatter = eachSystem (system: (treefmtFor system).config.build.wrapper);

      checks = eachSystem (system: {
        formatting = (treefmtFor system).config.build.check self;
      });

      nixosConfigurations.nixos = mkHost "nixos";
      nixosConfigurations.vmtest = mkHost "vmtest";
    };
}
