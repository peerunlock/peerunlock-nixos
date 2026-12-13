# PeerUnlock for Nix

Install the official PeerUnlock client on x86_64 Linux, ARM64 Linux or Apple Silicon. Both Linux systems also provide `peerunlockd` and a NixOS module for unlocking an encrypted disk during early boot. Use the same release for the client and the booted daemon. [Upstream release](https://github.com/peerunlock/peerunlock/releases/tag/v0.1.3) · [Platform and boot limits](https://github.com/peerunlock/peerunlock/blob/v0.1.3/docs/releases/v0.1.0.md#deployment-limits)

## Install the client

Use `nix run` for a single invocation or `nix profile add` for a persistent installation.

```sh
nix run github:peerunlock/peerunlock-nixos/v0.1.3 -- --version
nix profile add github:peerunlock/peerunlock-nixos/v0.1.3#peerunlock
```

To use the client in a temporary shell, run `nix shell github:peerunlock/peerunlock-nixos/v0.1.3#peerunlock`. Follow the upstream quickstart to pair your client with a server. [Client setup and first unlock](https://github.com/peerunlock/peerunlock/blob/v0.1.3/docs/guides/QUICKSTART.md)

## Install with NixOS or Home Manager

Add the distribution to your flake inputs and include `peerunlockDist` in the arguments to `outputs`.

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

Add the distribution module to the server’s NixOS configuration.

```nix
modules = [
  ./configuration.nix
  peerunlockDist.nixosModules.default
];
```

The module selects the matching prebuilt daemon by default. You can override `boot.initrd.services.peerunlock.package` with a compatible package providing `bin/peerunlockd`. Follow the server guide to configure the disk target, provision the server identity and authorize clients. Rebuild and boot the new generation, keeping local console recovery available. [NixOS server setup](https://github.com/peerunlock/peerunlock/blob/v0.1.3/docs/guides/NIXOS.md)

## Pin, update and roll back

The input above pins a release tag. To upgrade, change the tag and run `nix flake update peerunlockDist`. To follow the distribution’s main branch, use `github:peerunlock/peerunlock-nixos` and update the same input. Commit your `flake.lock` and deploy matching client and server releases.

To roll back, restore the previous input and lock, rebuild, and boot the matching server generation. Check older generations for revoked peers before using them. For a profile installation, `nix profile rollback` restores the previous retained generation.

## Licensing

The packaging code is available under either the MIT or Apache-2.0 license. Each package installs its complete upstream notice at `share/licenses/<program>/LICENSES.txt`. [MIT](LICENSE-MIT) · [Apache-2.0](LICENSE-APACHE)
