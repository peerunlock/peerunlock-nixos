# PeerUnlock release binaries for Nix

Local candidate for `peerunlock/peerunlock-nixos`. Native qualification of the simplified installer and publication are pending. The remote examples below describe use after publication. From a locked local checkout use `.` in place of the remote flake reference.

This flake installs the official PeerUnlock **0.1.1** executables and their complete platform notices. The Linux module comes from the exact application release commit. The application repository maintains the Rust programs, protocol, NixOS integration, provisioning helpers, source packages and release artifacts. [Application release](https://github.com/peerunlock/peerunlock/releases/tag/v0.1.1)

| Native Nix system | Packages |
| --- | --- |
| `x86_64-linux`, `aarch64-linux` | `peerunlock` (default client), `peerunlockd` |
| `aarch64-darwin` | `peerunlock` (default client) |

ARM Linux encrypted boot and physical ARM servers remain unqualified. The release excludes Neoverse V1/V2/V3 guests that mask SHA3. The Mac build is Apple Silicon only, ad hoc signed, and lacks notarization. Older macOS releases remain unqualified. See the upstream guides for the supported x86_64 NixOS boot chain and cryptsetup prerequisites. [Deployment limits](https://github.com/peerunlock/peerunlock/blob/v0.1.1/docs/releases/v0.1.0.md#deployment-limits)

## Install the client

For a temporary client, a development shell, or a persistent user profile, choose the corresponding command. All three select the same tagged client.

```sh
nix run github:peerunlock/peerunlock-nixos/v0.1.1 -- --version
nix shell github:peerunlock/peerunlock-nixos/v0.1.1#peerunlock --command peerunlock --version
nix profile add github:peerunlock/peerunlock-nixos/v0.1.1#peerunlock
```

For declarative installation, add the distribution input to your flake and accept `peerunlockDist` in its `outputs` arguments.

```nix
inputs.peerunlockDist.url = "github:peerunlock/peerunlock-nixos";
```

On a NixOS client, include this module in the host's `modules` list.

```nix
({ pkgs, ... }: {
  environment.systemPackages = [
    peerunlockDist.packages.${pkgs.stdenv.hostPlatform.system}.peerunlock
  ];
})
```

In an existing Home Manager configuration, include this module in its `modules` list.

```nix
({ pkgs, ... }: {
  home.packages = [
    peerunlockDist.packages.${pkgs.stdenv.hostPlatform.system}.peerunlock
  ];
})
```

## Use the server module

In the server flake, import the adapter once in the NixOS host's `modules` list. Keep the host's PeerUnlock options in its own configuration.

```nix
modules = [
  ./configuration.nix
  peerunlockDist.nixosModules.default
];
```

The adapter selects the matching Linux binary for `boot.initrd.services.peerunlock.package`. An ordinary assignment to that option overrides the default. An override must provide `bin/peerunlockd`, and the administrator takes responsibility for its compatibility. A daemon-only package install uses `#peerunlockd` on Linux. Enabling a boot service also requires host configuration, a verified client allowlist, separate server identity provisioning and a rebuilt, booted generation. Follow the guide for the selected release and retain independent local console recovery. [Server guide for v0.1.1](https://github.com/peerunlock/peerunlock/blob/v0.1.1/docs/guides/NIXOS.md) · [Client enrollment](https://github.com/peerunlock/peerunlock/blob/v0.1.1/docs/guides/QUICKSTART.md)

## Pin, update and roll back

The consumer's committed `flake.lock` pins the packaging commit and its inputs. A default-branch input follows reviewed adoptions on `main` when you run `nix flake update peerunlockDist`. Inspect the lock diff, application version and module revision before deploying. Use the same release for the client and the **booted** daemon.

For an immutable selection, use `github:peerunlock/peerunlock-nixos/v0.1.1` or a full **distribution** commit ID. A named-input update retains an immutable tag. Edit the ref to the next approved tag to upgrade. To roll back, restore the earlier input declaration and lock, rebuild the client and server configurations and boot the corresponding server generation. Check retained generations for obsolete identities and revoked peers before selecting one.

For a branch-based profile entry, find its name with `nix profile list` and use `nix profile upgrade NAME`. Select a new tag explicitly for tagged installs. `nix profile rollback` restores the previous retained profile generation.

## Adopt a published release

After the application release is public, verify the peeled tag commit, successful tagged publication attempt, archive manifest, five downloaded archives, executable members and platform notices. Inspect the module and its relative helpers at that commit. In one review update `release.nix`, the application tag in the raw-source input in `flake.nix` and its generated lock entry. Keep Nixpkgs refreshes separately reviewable.

Verify each newly selected artifact on its native system. Carry forward applicable evidence for unchanged packaging and integration. Matching executable digests also carry forward the application's release evidence within its recorded limits. Once accepted, advance distribution `main` and create an immutable distribution tag matching the application version, initially `v0.1.1`. A packaging-only repair uses a new distribution commit and keeps the same application version and published bytes. Existing version tags stay fixed. Publication uses the application project's existing archives. [Maintainer procedure](CONTRIBUTING.md)

Packaging code is available under either the MIT or Apache-2.0 license. Each installed program carries its complete upstream notice at `share/licenses/<program>/LICENSES.txt`. [MIT](LICENSE-MIT) · [Apache-2.0](LICENSE-APACHE)
