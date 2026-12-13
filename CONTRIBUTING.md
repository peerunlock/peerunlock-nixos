# Adopt a PeerUnlock release

This procedure is for distribution maintainers. To update an existing
installation, see [Pin, update and roll back](README.md#pin-update-and-roll-back).

1. Select a published application release. Verify the archive checksums, executable digests and platform notices against its release evidence. Reuse upstream native verification for byte-identical executables.
2. Update the version and digests in `release.nix` and the application tag in `releaseSrc.url` in `flake.nix`.
3. Run `nix flake lock` and review the lock diff. Confirm that the locked application revision matches the commit identified by the upstream tag.
4. Run `nix flake check -L`, the ordinary distribution gate. Use additional checks when a specific change or observed problem warrants them.
5. Publish the reviewed distribution commit on `main` and tag it with the matching application version. A packaging-only correction can ship as a later commit for the same release. Keep existing version tags fixed.

## Optional jailed coding agent

On x86_64 or ARM64 Linux, run this command from the repository root to launch Codex.

```sh
nix run ./tools/agents#jailed-codex
```

The agent can run `install.sh` and `tests/contents.py` on verified archives.
The maintainer updates and reviews the root `flake.lock` and runs Nix and
native system checks outside the jail.
