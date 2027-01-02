<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Update the server

Get a change onto the `server` host. Use this after merging a change that affects the server and you do not want to wait for the daily upgrade.

## Prerequisites

- SSH access to the server ([Use the git server](06-use-the-git-server.md), step 1).

## Steps

1. **Release the change to `main`.** The server builds itself from GitHub `main`, not from a local checkout: feature → `develop` → release → `main`.

2. **Wait, or apply it now.** The daily auto-upgrade switches to the newest `main` and reboots only between 00:00 and 03:00 when a reboot is needed. To apply it now:

   ```sh
   ssh fkp@git.fkp.my.id 'sudo nixos-rebuild switch --override-input nixpkgs https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.xz --refresh --flake "git+https://github.com/farhnkrnapratma/nixos?ref=main#server"'
   ```

   `--refresh` makes Nix fetch `main` again; without it, Nix may reuse a cached copy and rebuild the old configuration. `--override-input` takes the newest nixpkgs-unstable instead of the one in `flake.lock`. The auto-upgrade passes both. Evaluating its service shows the exact command:

   ```sh
   nix eval --raw .#nixosConfigurations.server.config.systemd.services.nixos-upgrade.script
   ```

   Output (the relevant line):

   ```text
   nixos-rebuild switch --override-input nixpkgs https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.xz --refresh --flake git+https://github.com/farhnkrnapratma/nixos?ref=main
   ```

   To see first whether there is anything new, without changing the server:

   ```sh
   ssh fkp@git.fkp.my.id 'nixos-rebuild dry-build --override-input nixpkgs https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.xz --refresh --flake "git+https://github.com/farhnkrnapratma/nixos?ref=main#server"'
   ```

   When the server already runs the newest `main`, the output ends with only `building the system configuration...` and no list of derivations.

3. **Test a branch before release** (optional). Push the branch and build that ref instead: `…?ref=feature/my-change#server`.

## Troubleshooting

- **The server rebuilt the old configuration:** `--refresh` was missing.
- **`lacks a signature by a trusted key`** when using `nix copy`: build on the server from git instead of copying a local build.

## See also

- [Hosts and profiles › Automatic upgrades](../03-reference/01-hosts-and-profiles.md#automatic-upgrades)

---

← [Use the git server](06-use-the-git-server.md) · [Index](../README.md) · [Troubleshooting](08-troubleshooting.md) →
