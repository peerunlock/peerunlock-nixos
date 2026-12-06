# Qualifying a distribution change

Work from this repository root. The application owns source builds, module implementation, provisioning and release publication. The distribution owns release selection, byte-preserving installation, module selection and consumer behavior. Review the release record and any module-interface changes before adopting new bytes. [v0.1.1 release](https://github.com/peerunlock/peerunlock/releases/tag/v0.1.1) · [Tagged verification jobs](https://github.com/peerunlock/peerunlock/actions/runs/47595244446/attempts/1/jobs)

## Unprivileged checks

Use Bash, GNU tar, gzip, Info-ZIP, awk, GNU coreutils, diff and Python 3.11 or newer. The fixtures call the production install phase with disposable archives. They cover both formats, missing, duplicate, nested and extra members, symlinks, wrong modes, truncation and incorrect member hashes.

```sh
python3 -B tests/fixtures.py install.sh
for script in install.sh tests/*.sh; do bash -n "$script" || exit 1; done
git diff --check
```

## Lock and inspect

The maintainer generates the initial lock on a native Nix host. For the initial uncommitted directory the explicit path reference also works before a first Git commit. Include the generated lock in review and in the published tree. On later adoptions update the application tag in `releaseSrc.url` alongside the manifest and regenerate the affected entry. Review changes to the independent packaging Nixpkgs pin separately.

```sh
nix flake lock "path:$PWD"
git add --intent-to-add -- flake.lock
git diff -- flake.lock
metadata=$(nix eval --json --file ./release.nix)
tag=$(printf '%s' "$metadata" | jq -r '"v" + .version')
rev=$(git ls-remote --exit-code https://github.com/peerunlock/peerunlock.git "refs/tags/$tag^{}" | cut -f1)
jq -e --arg rev "$rev" --arg tag "$tag" --arg nixpkgs 78cc855faf4382e44b781c23bf9f456b924ef0e2 '
  . as $lock | .nodes[.root].inputs as $inputs |
  ($inputs | keys) == ["nixpkgs","releaseSrc"] and
  ($lock.nodes | length) == 3 and
  ($lock.nodes[$inputs.releaseSrc] |
    .flake == false and .locked.rev == $rev and .original.ref == $tag and
    .locked.owner == "peerunlock" and .locked.repo == "peerunlock" and
    (.locked.narHash | startswith("sha256-"))) and
  ($lock.nodes[$inputs.nixpkgs] | .locked.rev == $nixpkgs and
    .locked.owner == "NixOS" and .locked.repo == "nixpkgs" and
    (.locked.narHash | startswith("sha256-")))' flake.lock
nix flake metadata --no-update-lock-file
```

Check the source revision against the official peeled application tag. For v0.1.1 it is `33156ce712742e5de07cf8ff41c32e9747255601`. The root checks also read the upstream workspace version and tagged notice digests.

## Native gate and independent builds

On each supported native system run the distribution root gate. Use a fresh disposable native builder for the initial independent builds, inspect its cold plan, then realize each selected package. Record the revision, system, Nix version and results. The Linux gate uses the tagged module fixture to unpack a synthetic initrd. It does not require an encrypted device.

```sh
nix flake check -L --no-update-lock-file
nix build --no-link -L .#peerunlock
# On Linux
nix build --no-link -L .#peerunlockd
```

For graph, output and closure inspection, run the following in **Bash** on a fresh native builder before the root gate has warmed the store. Use the inspection tools in that host's environment. Keep the resulting logs outside the checkout. A substituted output still has a derivation graph to inspect.

```bash
set -euo pipefail
system=$(nix eval --impure --raw --expr builtins.currentSystem)
evidence=$(mktemp -d)
programs=(peerunlock)
if [[ $system == *-linux ]]; then programs+=(peerunlockd); fi
for name in "${programs[@]}"; do
  nix build --dry-run ".#$name"
  nix derivation show --recursive ".#$name" > "$evidence/$name.json"
  drv=$(nix path-info --derivation ".#$name")
  archiveDrv=$(nix eval --raw ".#$name.src.drvPath")
  nix-store --query --requisites "$drv" > "$evidence/$name.graph"
  grep '\.drv$' "$evidence/$name.graph" > "$evidence/$name.drvs"
  grep -E '/[a-z0-9]+-peerunlock' "$evidence/$name.drvs" | sort > "$evidence/selected"
  printf '%s\n' "$drv" "$archiveDrv" | sort | diff -u - "$evidence/selected"
  if grep -Ei '/[a-z0-9]+-(rustc([-_.]|$)|rust-bootstrap|cargo([-_.]|$)|crane|cargo-vendor|vendor-cargo|aws-lc|.*-cargo-(deps|artifacts))' "$evidence/$name.drvs"; then
    exit 1
  fi
  out=$(nix build -L --no-link --print-out-paths ".#$name")
  archive=$(nix build --no-link --print-out-paths ".#$name.src")
  test "$("$out/bin/$name" --version)" = "$name $(nix eval --raw ".#$name.version")"
  if [[ $system == *-linux ]]; then
    tar -xzOf "$archive" "$name" | cmp - "$out/bin/$name"
    tar -xzOf "$archive" LICENSES.txt | cmp - "$out/share/licenses/$name/LICENSES.txt"
    readelf -Whld "$out/bin/$name" > "$evidence/$name.elf"
    if grep -E 'INTERP|\(NEEDED\)' "$evidence/$name.elf"; then exit 1; fi
    test -z "$(nix-store --query --references "$out")"
    test "$(nix path-info -r "$out")" = "$out"
    nix path-info -r --closure-size "$out"
  else
    unzip -p "$archive" "$name" | cmp - "$out/bin/$name"
    unzip -p "$archive" LICENSES.txt | cmp - "$out/share/licenses/$name/LICENSES.txt"
    test "$(/usr/bin/lipo -archs "$out/bin/$name")" = arm64
    /usr/bin/otool -L "$out/bin/$name"
    /usr/bin/codesign --verify --strict --verbose=2 "$out/bin/$name"
    /usr/bin/codesign -dvv "$out/bin/$name" 2>&1 | tee "$evidence/signature"
    grep -i adhoc "$evidence/signature"
  fi
done
```

Inspect the recursive graph and its input edges as well as the name filters. Identify the one versioned fetch and its extraction tools. Investigate any Rust compiler, Cargo, Crane, vendored sources, AWS-LC build, sibling artifact or source-built application. Inspect Apple load commands against the independently extracted archive executable and the upstream native verifier. A populated Nix cache alone cannot establish these properties.

The `contents` root check compares both members independently, checks exact file sets, modes, executable architecture and SHA-256, and invokes each native executable with `--version`. Linux also checks static linkage and installation into one collision-checking environment. To diagnose the module checks from the Linux root run:

```sh
system=$(nix eval --impure --raw --expr builtins.currentSystem)
nix eval --raw ".#checks.$system.adapter.drvPath"
nix build -L --no-link ".#checks.$system.adapter"
nix build -L --no-link ".#checks.$system.contents"
nix build -L --no-link ".#checks.$system.initrd-module"
```

The adapter evaluation compares derivation paths for the default and an administrator's ordinary override. Its host package set throws on any call to the upstream source recipe. The real NixOS fixture checks the enabled service, encrypted-device requester, independent console unit and the packed daemon against the selected binary. Together with the archive comparison this checks the actual initrd daemon against the released executable.

For a direct comparison using the same realized image, run in Bash with GNU cpio available.

```bash
set -euo pipefail
system=$(nix eval --impure --raw --expr builtins.currentSystem)
image=$(nix build --no-link --print-out-paths ".#checks.$system.initrd-module.enabledImage")
daemon=$(nix build --no-link --print-out-paths .#peerunlockd)/bin/peerunlockd
archive=$(nix build --no-link --print-out-paths .#peerunlockd.src)
work=$(mktemp -d)
tar -xzOf "$archive" peerunlockd > "$work/released"
gzip -dc "$image/initrd" | cpio --quiet -i --to-stdout "${daemon#/}" ".$daemon" > "$work/packed"
cmp "$work/released" "$work/packed"
```

## Fetch and consumer checks on the maintainer host

With the distribution locked and the native package's build dependencies available, run these in the distribution root. The first uses the pinned flat fetcher, random local fixture bytes, a store-visible `file://` origin and disabled substitution. It requires a digest-mismatch diagnostic, a cold missing-file failure and successful warm offline reuse. The second creates temporary local Git histories with two synthetic versions and a packaging-only correction. It evaluates the real distribution adapter and package selections, exercises branch and tag pins, then restores the original consumer declaration and lock. It only evaluates the synthetic versions. The official package builds above supply the byte evidence.

```sh
bash tests/fetch.sh
bash tests/consumer.sh
nix run . -- --version
nix shell .#peerunlock --command peerunlock --version
profileDir=$(mktemp -d)
nix profile add --profile "$profileDir/profile" .#peerunlock
"$profileDir/profile/bin/peerunlock" --version
# Linux only, using the same disposable profile
nix profile add --profile "$profileDir/profile" .#peerunlockd
"$profileDir/profile/bin/peerunlockd" --version
nix profile rollback --profile "$profileDir/profile"
test ! -e "$profileDir/profile/bin/peerunlockd"
"$profileDir/profile/bin/peerunlock" --version
```

For a Home Manager smoke check, use a disposable copy of an existing locked Home Manager consumer on a supported system. Add the README's input and `home.packages` example. Point the input to `path:/absolute/path/to/peerunlock-nixos` during local review. Build its activation package without activating it, then run the installed client from the generated package environment.

```sh
# Set fixtureName to the existing homeConfigurations attribute in the disposable consumer.
homeOut=$(nix build --no-link --print-out-paths ".#homeConfigurations.$fixtureName.activationPackage")
"$homeOut/home-path/bin/peerunlock" --version
```

Record only checks actually run. A build or fixture comparison establishes neither a new boot qualification nor broader hardware support. Independent release evidence applies when the executable digests match. Acceptance of this packaging milestone does not require rebuilding upstream release artifacts or rerunning application comprehensive qualification.
