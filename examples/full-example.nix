{
  description = "Full example of tglock-flake";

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
          tglock-flake.nixosModules.default

          {
            services.tglock = {
              enable = true; # Enable TGLock service
              bind = "0.0.0.0"; # IP address; allows anyone on the LAN to connect
              openFirewall = true; # Opens the firewall port for LAN clients
              port = 8040; # TCP port for LAN access
              # workers = [ "soft-credit-83e2.example.workers.dev" ]; # Your Cloudflare Worker hostname from https://dash.cloudflare.com
              # secretFile = "/var/lib/tglock/secret"; # The file must exist
            };
          }
        ];
      };
    };
}
