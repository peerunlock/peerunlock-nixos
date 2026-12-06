{ self, nixpkgs, releaseSrc, release, system, pkgs }:

let
  inherit (pkgs) lib;
  packages = self.packages.${system};
  linux = pkgs.stdenv.hostPlatform.isLinux;
  programs = [ "peerunlock" ] ++ lib.optional linux "peerunlockd";
  platform = release.platforms.${system};
  cargo = builtins.fromTOML (builtins.readFile (releaseSrc + "/Cargo.toml"));
  approved = builtins.fromJSON (builtins.readFile (releaseSrc + "/nix/licenses/reviewed.json"));
  rejected = target: pname: !(builtins.tryEval (pkgs.callPackage ../package.nix {
    inherit pname release;
    stdenvNoCC = pkgs.stdenvNoCC // { hostPlatform = { system = target; }; };
  })).success;

  # Evaluate the real module with only its package selection in scope. Any
  # evaluation of the upstream option default must hit this throwing callPackage.
  selected = extra: (lib.evalModules {
    modules = [
      self.nixosModules.default
      {
        _module.check = false;
        _module.args = {
          pkgs = {
            inherit (pkgs) stdenv;
            callPackage = _: throw "upstream source package default evaluated";
          };
          utils = {};
        };
      }
      extra
    ];
  }).config.boot.initrd.services.peerunlock.package;
in
assert builtins.attrNames self.packages == [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ];
assert builtins.attrNames packages == [ "default" ] ++ programs;
assert packages.default.drvPath == packages.peerunlock.drvPath;
assert rejected system (if linux then "unknown" else "peerunlockd");
assert rejected "x86_64-darwin" "peerunlock" && rejected "riscv64-linux" "peerunlock";
assert !linux || packages.peerunlock.drvPath != packages.peerunlockd.drvPath;
assert cargo.workspace.package.version == release.version;
assert approved.licenses.${system} == platform.notice;
{
  fixtures = pkgs.runCommand "peerunlock-archive-fixtures" {
    nativeBuildInputs = [ pkgs.python3 pkgs.unzip ];
  } ''
    python3 -B ${./fixtures.py} ${../install.sh}
    touch "$out"
  '';

  contents = pkgs.runCommand "peerunlock-release-contents" {
    nativeBuildInputs = [ pkgs.python3 ] ++ lib.optional linux pkgs.binutils;
  } (lib.concatMapStrings (name:
    let pkg = packages.${name}; artifact = platform.programs.${name}; in ''
      python3 ${./contents.py} ${pkg.src} ${pkg} ${name} ${system} \
        ${artifact.archive} ${artifact.executable} ${platform.notice}
      test "$(${pkg}/bin/${name} --version)" = "${name} ${release.version}"
    '') programs + ''touch "$out"'');
} // lib.optionalAttrs linux {
  coinstall = pkgs.buildEnv {
    name = "peerunlock-client-and-daemon";
    paths = map (name: packages.${name}) programs;
    ignoreCollisions = false;
  };

  adapter =
    assert (selected {}).drvPath == packages.peerunlockd.drvPath;
    assert (selected { boot.initrd.services.peerunlock.package = pkgs.hello; }).drvPath == pkgs.hello.drvPath;
    pkgs.runCommand "peerunlock-adapter-selection" {} ''touch "$out"'';

  initrd-module = import (releaseSrc + "/nix/tests/initrd-module.nix") {
    inherit pkgs nixpkgs;
    module = self.nixosModules.default;
    inherit (packages) peerunlockd;
  };
}
