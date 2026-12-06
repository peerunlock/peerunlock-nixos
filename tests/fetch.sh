# Run from the distribution root after building the native package's fetch tools.
set -euo pipefail
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export fixtureDir="$work/origin"
mkdir "$fixtureDir"
python3 -c 'import secrets, sys; sys.stdout.buffer.write(secrets.token_bytes(32))' > "$fixtureDir/available"
export fixtureHash
fixtureHash=$(nix hash file --type sha256 --base16 "$fixtureDir/available")
fetch() {
    fixtureMember=$1 fixtureDigest=$2 nix build --impure --no-link --print-out-paths \
        --option substitute false "${@:3}" --expr '
          let
            dist = builtins.getFlake (toString ./.);
            pkgs = dist.inputs.nixpkgs.legacyPackages.${builtins.currentSystem};
            origin = builtins.path { path = /. + builtins.getEnv "fixtureDir"; name = "fixture-origin"; };
          in (pkgs.fetchurl.override { hashedMirrors = []; }) {
            name = "peerunlock-fetch-fixture-${builtins.getEnv "fixtureHash"}";
            url = "file://${origin}/${builtins.getEnv "fixtureMember"}";
            sha256 = builtins.getEnv "fixtureDigest";
            curlOptsList = [ "--retry" "0" ];
          }'
}
if fetch missing "$fixtureHash" -L > "$work/log" 2>&1; then
    echo 'missing cold fixture realized' >&2; exit 1
fi
grep -i 'cannot download' "$work/log"
if fetch available "$(printf '%064d' 0)" > "$work/log" 2>&1; then
    echo 'wrong hash accepted' >&2; exit 1
fi
grep -i 'hash mismatch' "$work/log"
good=$(fetch available "$fixtureHash")
cmp "$fixtureDir/available" "$good"
test "$(fetch missing "$fixtureHash" --offline)" = "$good"
echo 'Wrong hash, cold missing origin and warm offline reuse passed'
