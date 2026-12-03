{
  description = "Minimal example of installing a TGLock package";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    tglock-flake = {
      url = "github:abrokov/tglock-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      tglock-flake,
      ...
    }:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./configuration.nix # Your main system configuration
          {
            environment.systemPackages = [
              tglock-flake.packages.${system}.tglock-cli
            ];
          }
        ];
      };
    };
}
