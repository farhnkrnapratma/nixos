<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Apply a host

This tutorial takes you from a fresh NixOS install to a machine running one of this flake's hosts. Follow it once, top to bottom. It takes about 30 minutes, most of it download time.

> [!WARNING]
> This is a personal configuration, provided as is. Read [Disclaimer and risks](../04-explanation/04-disclaimer-and-risks.md) first, and try it in a virtual machine before your own hardware.

## Prerequisites

- NixOS installed on the target machine, with network access.
- Flakes enabled. Add this to `/etc/nixos/configuration.nix` and run `sudo nixos-rebuild switch` once:

  ```nix
  {
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
  }
  ```

- A copy of the age key that can edit the secrets (`~/.config/sops/age/keys.txt`) on some machine. Without it, a new host cannot be given access to the secrets. See [How secrets work](../04-explanation/02-how-secrets-work.md).

## 1. Get the flake

Clone the repository. The flake works from any directory; the `workstation` host expects it at `/home/fkp/Projects/nixos` for its daily auto-upgrade.

```sh
git clone https://github.com/farhnkrnapratma/nixos.git
cd nixos
```

## 2. See which hosts exist

Each host is one `nixosConfigurations` output. List them:

```sh
nix eval --json .#nixosConfigurations --apply builtins.attrNames
```

Output:

```json
["server","workstation"]
```

`workstation` is a laptop with GNOME; `server` is a headless VM. [Hosts and profiles](../03-reference/01-hosts-and-profiles.md) lists what each one includes. To build a different machine, first follow [Add a host](../02-guides/02-add-a-host.md), then come back here.

## 3. Check the configuration

`nix flake check` evaluates every host, the dev shell and the formatter, and checks the formatting. Nothing is installed.

```sh
nix flake check
```

Output (the end of it):

```text
✅ devShells.x86_64-linux.default (build skipped)
✅ formatter.x86_64-linux (build skipped)
✅ nixosConfigurations.server (build skipped)
✅ nixosConfigurations.workstation (build skipped)
warning: The following flake outputs are unchecked: modules.
running 1 flake checks...
treefmt-check> formatted 63 files (0 changed) in 295ms
✅ checks.x86_64-linux.treefmt
```

The `modules` warning is expected: `modules` is this flake's library of features (see [The dendritic layout](../04-explanation/01-dendritic-layout.md)) and Nix has no check for it.

## 4. Give the host access to the secrets

The host decrypts `secrets/secrets.yaml` at boot with its own SSH host key. If that key is not yet a recipient, the user's password hash cannot be decrypted and you cannot log in after the switch. Do [Give a host access to the secrets](../02-guides/04-give-a-host-access-to-secrets.md) now, then continue.

## 5. Dry-run the build

A dry run shows what would be built and downloaded, without doing it:

```sh
nixos-rebuild dry-build --flake .#server
```

Output on the `server` VM, which already runs this configuration (nothing new to build):

```text
building the system configuration...
```

On a machine that is not NixOS yet, the same check is `nix build .#nixosConfigurations.server.config.system.build.toplevel --dry-run`. Its output for `server`:

```text
these 5 derivations will be built:
  /nix/store/1vvvwmy6iwa2jk51iwzrs6m97lmli4fl-manifest-for-users.json.drv
  /nix/store/as0f55vlhzhsmkn1cpc5yag1cfvrzzd1-manifest.json.drv
  /nix/store/388gkp340azy2cwvy1xs50lb4xa04z05-activate.drv
  /nix/store/jzdij92g1kszw70mmi3vjswlwpzbqbfr-dry-activate.drv
  /nix/store/cbzgnil19lj9pwi7s0m2207xfqcclsgg-nixos-system-server-27.05.20261215.0826434.drv
```

`workstation` is much larger. Its dry run starts with `these 258 derivations will be built` and ends with `these 1004 paths will be fetched (4.0 GiB download, 12.8 GiB unpacked)` (output shortened). The store hashes on your machine will differ.

## 6. Switch

Build the configuration and make it the running system:

```sh
sudo nixos-rebuild switch --flake .#server
```

Replace `server` with your host. When it finishes, reboot if the kernel changed. From now on the host also upgrades itself daily; see [Hosts and profiles](../03-reference/01-hosts-and-profiles.md#automatic-upgrades).

## Troubleshooting

- **`error: experimental Nix feature 'flakes' is disabled`:** flakes are not enabled yet; see the prerequisites.
- **`HTTP error 403 … rate limit exceeded`:** see [Troubleshooting](../02-guides/08-troubleshooting.md#http-error-403--api-rate-limit-exceeded-when-fetching-the-flake).
- **No password works after the switch:** the host could not decrypt its secrets. See [Troubleshooting](../02-guides/08-troubleshooting.md#the-host-cant-decrypt-secrets-at-boot).

## Next steps

- [Add a program](../02-guides/01-add-a-program.md): your first change.
- [Tasks](../03-reference/03-tasks.md): the `run` shortcuts for checking, formatting and rebuilding.

---

[Index](../README.md) · [Add a program](../02-guides/01-add-a-program.md) →
