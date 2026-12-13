{
  description = "Official PeerUnlock release binaries and matching NixOS module";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/78cc855faf4382e44b781c23bf9f456b924ef0e2";
  inputs.releaseSrc = {
    url = "github:peerunlock/peerunlock/v0.1.3";
    flake = false;
  };

  outputs = { self, nixpkgs, releaseSrc }:
    let
      release = import ./release.nix;
      forSystems = nixpkgs.lib.genAttrs (builtins.attrNames release.platforms);
    in {
      packages = forSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          packages = builtins.mapAttrs (pname: _: pkgs.callPackage ./package.nix {
            inherit pname release;
          }) release.platforms.${system}.programs;
        in packages // { default = packages.peerunlock; });

      nixosModules.default = { lib, pkgs, ... }: {
        imports = [ (releaseSrc + "/nix/modules/peerunlock.nix") ];
        boot.initrd.services.peerunlock.package =
          lib.mkDefault self.packages.${pkgs.stdenv.hostPlatform.system}.peerunlockd;
      };

      checks = forSystems (system: import ./tests {
        inherit self nixpkgs releaseSrc release system;
        pkgs = nixpkgs.legacyPackages.${system};
      });
    };
}
