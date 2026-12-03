{
  description = "Minimal module example of tglock-flake";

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
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./configuration.nix # Your main system configuration
          tglock-flake.nixosModules.default
          {
            services.tglock.enable = true;
          }
        ];
      };
    };
}
