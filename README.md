# PeerUnlock for Nix

**Peer-to-peer remote disk unlocking at boot. No SSH, VPNs, port forwarding, or dedicated key servers.**

This flake packages the official [PeerUnlock v0.1.3 release](https://github.com/peerunlock/peerunlock/releases/tag/v0.1.3).
Use the same release for the desktop CLI and the daemon in the **booted** initrd.
[Matching releases](https://github.com/peerunlock/peerunlock/blob/main/docs/guides/README.md#matching-releases) · [Qualified platforms](https://github.com/peerunlock/peerunlock/blob/main/docs/guides/README.md#qualified-platforms)

- **Desktop client** — `peerunlock` is the default package on x86_64 Linux, ARM64 Linux and Apple Silicon macOS. Client-only installations need no server module.
- **NixOS server** — The [server module](#configure-a-nixos-server) selects `peerunlockd`, available on both Linux architectures. Server integration is qualified on x86_64 NixOS and remains unqualified on ARM64.

For an existing installation, see [Pin, update and roll back](#pin-update-and-roll-back).

## Install the client

With flakes enabled, install the desktop client in your Nix profile and check its version.

```sh
nix profile add github:peerunlock/peerunlock-nixos/v0.1.3#peerunlock
peerunlock --version
```

Expect `peerunlock 0.1.3`. Follow the [quickstart for enrollment and your first unlock](https://github.com/peerunlock/peerunlock/blob/main/docs/guides/QUICKSTART.md).

Use `nix run` for a single invocation or `nix shell` for a temporary shell.

```sh
nix run github:peerunlock/peerunlock-nixos/v0.1.3 -- --version
nix shell github:peerunlock/peerunlock-nixos/v0.1.3#peerunlock
```

## Install with NixOS or Home Manager

Add this release pin to your `flake.nix` and include `peerunlockDist` in the arguments to `outputs`.

```nix
inputs.peerunlockDist.url = "github:peerunlock/peerunlock-nixos/v0.1.3";
```

For a NixOS client, add this module to the host’s `modules` list.

```nix
({ pkgs, ... }: {
  environment.systemPackages = [
    peerunlockDist.packages.${pkgs.stdenv.hostPlatform.system}.peerunlock
  ];
})
```

For Home Manager, add this module to the home configuration’s `modules` list.

```nix
({ pkgs, ... }: {
  home.packages = [
    peerunlockDist.packages.${pkgs.stdenv.hostPlatform.system}.peerunlock
  ];
})
```

## Configure a NixOS server

Use the [same flake input](#install-with-nixos-or-home-manager) on the server.
Append `peerunlockDist.nixosModules.default` to the host’s existing `modules` list.

```nix
modules = [
  ./configuration.nix
  peerunlockDist.nixosModules.default
];
```

The module selects the matching prebuilt daemon by default. An explicit
`boot.initrd.services.peerunlock.package` takes precedence and must provide
a compatible `bin/peerunlockd`. When switching from a source build, replace
the old module import and remove its package override to use the prebuilt daemon.

Importing the module alone leaves the service disabled. Follow the
[NixOS server setup guide](https://github.com/peerunlock/peerunlock/blob/main/docs/guides/NIXOS.md)
for prerequisites, identity provisioning, client authorization, disk and network
configuration, and boot entry installation. Keep [local console recovery](https://github.com/peerunlock/peerunlock/blob/main/docs/guides/TROUBLESHOOTING.md) available.

## Pin, update and roll back

Keep existing identity files, client enrollments and server configuration,
including the disk target and current allowlist. Skip `init` during routine
upgrades. Follow the [upstream upgrade and rollback guide](https://github.com/peerunlock/peerunlock/blob/main/docs/guides/UPGRADING.md)
to coordinate clients and servers. Unlock locally while versions differ.

### Nix profile

Record the current generation with `nix profile history` and check the entry
name with `nix profile list`. To move from an older tag to v0.1.3, replace
the entry. Substitute its actual name in the first command if it differs.

```sh
nix profile remove peerunlock
nix profile add github:peerunlock/peerunlock-nixos/v0.1.3#peerunlock
peerunlock --version
```

If you installed from `github:peerunlock/peerunlock-nixos#peerunlock` to follow
`main`, use `nix profile upgrade peerunlock` instead. It follows the original
reference and cannot switch release tags.

To roll back, run `nix profile rollback --to 12` with your recorded generation
in place of `12`. This restores the **whole profile**. A single `nix profile rollback`
after removing and adding the client can leave it absent.

### NixOS and Home Manager

1. Change the tag in `inputs.peerunlockDist.url` to `v0.1.3` in each consuming flake. If you follow `github:peerunlock/peerunlock-nixos` on `main`, keep the URL unchanged.
2. Run `nix flake update peerunlockDist` from each flake directory. Check that any daemon package override selects the intended release. Review and commit the input and `flake.lock` changes.
3. Rebuild and activate the client configuration. On the server, [install the new boot entry](https://github.com/peerunlock/peerunlock/blob/main/docs/guides/NIXOS.md#install-the-boot-entry). The new daemon takes effect when you boot that entry.

To roll back, restore the previous distribution input and corresponding lock
entries, then repeat step 3. Preserve security fixes and current revocations.
Check older boot entries for revoked peers before using them.

## Licensing

The packaging code is available under either the MIT or Apache-2.0 license. Each package installs its complete upstream notice at `share/licenses/<program>/LICENSES.txt`. [MIT](LICENSE-MIT) · [Apache-2.0](LICENSE-APACHE)
