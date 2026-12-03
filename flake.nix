{
  description = "TGLock CLI and GUI packages with a NixOS module";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # The upstream repository is not a flake, so it is imported as a plain
    # source tree. The default branch is tracked here; flake.lock pins the
    # exact revision and `nix flake update tglock` moves it forward.
    tglock = {
      url = "github:by-sonic/tglock";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      tglock,
      ...
    }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;

      mkTglockCli = pkgs: pkgs.callPackage ./package.nix { inherit tglock; };
      mkTglockGui = pkgs: pkgs.callPackage ./gui.nix { inherit tglock; };
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = mkTglockCli pkgs;
          tglock-cli = mkTglockCli pkgs;
          tglock-gui = mkTglockGui pkgs;
        }
      );

      overlays.default = final: _prev: {
        tglock-cli = mkTglockCli final;
        tglock-gui = mkTglockGui final;
      };

      nixosModules.default = import ./module.nix { inherit tglock; };
    };
}
