# Native maintainer test. All commits and tags are confined to the temporary directory.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
app=$tmp/app
dist=$tmp/dist
consumer=$tmp/consumer
for dir in "$app" "$dist" "$consumer"; do
    git init -q -b main "$dir"
    git -C "$dir" config user.name Fixture
    git -C "$dir" config user.email fixture@example.invalid
done

# Give both synthetic releases a distinguishable raw module and a real commit.
mkdir -p "$app/nix/modules"
cat > "$app/nix/modules/peerunlock.nix" <<'NIX'
{ lib, ... }: {
  options.boot.initrd.services.peerunlock.package = lib.mkOption { type = lib.types.package; };
  options.fixtureVersion = lib.mkOption { default = builtins.readFile ../../version; };
}
NIX
publish_fixture() {
    local version=$1
    printf %s "$version" > "$app/version"
    git -C "$app" add .
    git -C "$app" commit -qm "$version"
    git -C "$app" tag "v$version"
    cp "$repo"/{package.nix,install.sh} "$dist/"
    sed -E "s|github:peerunlock/peerunlock/v[^\"]+|git+file://$app?ref=refs/tags/v$version|" \
        "$repo/flake.nix" > "$dist/flake.nix"
    sed -E "s/version = \"[^\"]+\"/version = \"$version\"/" \
        "$repo/release.nix" > "$dist/release.nix"
    git -C "$dist" add .
    nix flake lock "path:$dist"
    git -C "$dist" add flake.lock
    git -C "$dist" commit -qm "$version"
    git -C "$dist" tag "v$version"
}

publish_fixture 0.0.1
cd "$consumer"
cat > flake.nix <<NIX
{
  inputs.peerunlockDist.url = "git+file://$dist?ref=main";
  outputs = { peerunlockDist, ... }:
    let
      system = "x86_64-linux";
      packages = peerunlockDist.packages.\${system};
      host = peerunlockDist.inputs.nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [ peerunlockDist.nixosModules.default {
          environment.systemPackages = [ packages.peerunlock ];
        } ];
      };
      daemon = host.config.boot.initrd.services.peerunlock.package;
    in {
      selection = assert builtins.elem packages.peerunlock.outPath
          (map (p: p.outPath) host.config.environment.systemPackages);
        assert daemon.outPath == packages.peerunlockd.outPath;
        {
          client = packages.peerunlock.outPath;
          daemon = daemon.outPath;
          version = packages.peerunlock.version;
          moduleVersion = host.config.fixtureVersion;
          revision = peerunlockDist.inputs.releaseSrc.rev;
        };
    };
}
NIX
git add flake.nix
nix flake lock "path:$consumer"
git add flake.lock
git commit -qm 'initial consumer lock'
selection() { nix eval --no-update-lock-file --json .#selection; }
update() { nix flake update --refresh peerunlockDist; }
selection > "$tmp/one"
jq -e '.version == "0.0.1" and .moduleVersion == .version' "$tmp/one"
publish_fixture 0.0.2
selection | cmp - "$tmp/one"
update
selection > "$tmp/two"
jq -e --slurpfile old "$tmp/one" '
  .version == "0.0.2" and .moduleVersion == .version and .revision != $old[0].revision
  and .client != $old[0].client and .daemon != $old[0].daemon' "$tmp/two"

# A packaging-only correction can advance main with the same binaries and module.
printf '%s\n' 'Corrected installation example (fixture).' > "$dist/README.md"
git -C "$dist" add README.md
git -C "$dist" commit -qm 'packaging documentation correction'
update
jq -e --arg rev "$(git -C "$dist" rev-parse HEAD)" \
    '.nodes[.nodes[.root].inputs.peerunlockDist].locked.rev == $rev' flake.lock
selection | cmp - "$tmp/two"

sed 's/ref=main/ref=refs\/tags\/v0.0.1/' "$consumer/flake.nix" > "$tmp/tagged"
cp "$tmp/tagged" flake.nix
update
selection | cmp - "$tmp/one"
cp flake.lock "$tmp/tag-lock"
update
cmp flake.lock "$tmp/tag-lock"
sed 's/v0.0.1/v0.0.2/' "$tmp/tagged" > flake.nix
update
selection | cmp - "$tmp/two"
git restore flake.nix flake.lock
selection | cmp - "$tmp/one"
echo "Branch, correction, tags and restored consumer lock passed"
