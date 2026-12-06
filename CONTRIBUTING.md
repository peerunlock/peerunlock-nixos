# Qualifying a distribution change

1. Review the published application release and its successful tagged verification. Compare all five downloads with the published checksums. Inspect archive layout, executable digests and complete platform notices against the release evidence. Record the commit identified by the official application tag.
2. Update the version and reviewed digests in `release.nix` and the application tag in `releaseSrc.url` in `flake.nix`. Review the module and its relative provisioning helpers at that release.
3. Run `nix flake lock` and inspect `git diff -- flake.lock`. Check the raw source input’s original tag, resolved commit and NAR hash. The commit must match the peeled application tag. Review any independent Nixpkgs change separately.
4. Run `nix flake check -L` on the applicable native systems. For a release adoption, verify every newly selected archive. The gate checks the installed bytes and notices, architecture and version, Linux linkage and coexistence, adapter selection and the upstream initrd fixture. For an Apple Silicon client, also verify the installed signature:

   ```sh
   out=$(nix build --no-link --print-out-paths .#peerunlock)
   /usr/bin/codesign --verify --strict --verbose=2 "$out/bin/peerunlock"
   ```

5. When the recipe, tools or dependencies change, inspect each affected package with `nix derivation show --recursive .#peerunlock` or `.#peerunlockd`. Expect only its selected release archive and packaging tools. On Linux, `nix path-info -r "$out"` should list only the package itself. For build diagnosis use `nix build --no-link -L .#peerunlock` or, on Linux, `nix build --no-link -L .#peerunlockd`.
6. Record what ran and which earlier results apply. A metadata-only adoption can reuse packaging and integration evidence where the machinery and interfaces are unchanged. Exercise affected integration when the module, daemon layout or boot assumptions change. After review, publish the accepted distribution commit on `main` and tag the initial packaging of each application version with its immutable version tag. Packaging corrections can ship as later commits for the same release.

Agents run unprivileged local checks and `git diff --check`. The maintainer runs Nix and native qualification. [Release and consumer policy](README.md)
