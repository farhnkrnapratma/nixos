<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Structure

The flake is built with [flake-parts](https://flake.parts) and the
[dendritic pattern](https://github.com/mightyiam/dendritic). Every `.nix` file
under `modules/` is loaded automatically, and each file adds one feature. No
file lists the others: a feature becomes part of a machine only when a host or
profile imports it by name.

## Folders

| Folder | What's inside |
| --- | --- |
| `modules/flake/` | Flake plumbing: `env.nix` (shared settings), `hosts.nix` (turns every host into a `nixosConfiguration`), the dev shell and the formatter |
| `modules/hosts/<name>/` | One folder per machine: `default.nix` picks the features, `hardware.nix` describes the disks and firmware |
| `modules/profiles/` | Feature sets that hosts start from: `base`, `graphical`, `headless` |
| `modules/desktop/` | Desktops: GNOME, COSMIC |
| `modules/system/` | Boot, Nix settings, users, sops, auto-upgrade, zram, fonts, the CachyOS kernel |
| `modules/networking/` | NetworkManager, resolved, the firewall, Cloudflare WARP, Tailscale |
| `modules/services/` | Long-running services, such as the git server |
| `modules/programs/` | Apps and CLI tools, mostly as Home Manager modules |
| `modules/home/` | Home Manager settings that aren't a program (XDG, cursor, editorconfig) |
| `modules/users/` | User accounts, plus each user's Home Manager setup |
| `secrets/secrets.yaml` | Secrets, encrypted with sops; see [Secrets](05-secrets.md) |

## How a module is written

Each file sets one attribute under `flake.modules`:

```nix
{
  flake.modules.nixos.tailscale =
    { config, ... }:
    {
      services.tailscale.enable = true;
    };
}
```

- `flake.modules.nixos.<name>` is a NixOS module.
- `flake.modules.homeManager.<name>` is a Home Manager module.

A host or profile pulls features in by name:

```nix
{ config, ... }:
{
  flake.modules.nixos.server = {
    imports = with config.flake.modules.nixos; [ headless git_server tailscale ];
  };
}
```

## Shared settings: `modules/flake/env.nix`

`env.nix` holds the values that more than one module needs, and passes them to
every module as the `env` argument:

| Key | Meaning |
| --- | --- |
| `env.hosts.<name>.system` | The platform, such as `x86_64-linux` |
| `env.hosts.<name>.state_version` | NixOS `system.stateVersion` |
| `env.hosts.<name>.flake` | Where the host upgrades itself from (a local path or a `git+https` URL) |
| `env.hosts.<name>.part` | Disk paths used by `hardware.nix` (workstation only) |
| `env.users.<name>` | Account details: uid, description, editor, SSH keys, paths |
| `env.defaults.fonts` | Font families used by the desktop and terminal modules |

`modules/flake/hosts.nix` creates one `nixosConfigurations.<name>` for every
entry in `env.hosts`, and sets its hostname, platform and state version. Adding
a host therefore needs an `env.hosts` entry and a `modules/hosts/<name>/`
folder; see [Hosts](04-hosts.md).

## Adding a program

1. Create `modules/programs/<name>.nix` with a `flake.modules.homeManager.<name>`
   (or `nixos.<name>` for a system service).
2. Add `<name>` to the imports of the profile or host that should have it, for
   example `flake.modules.homeManager.base` in `modules/profiles/base.nix`.
3. Run `run fmt`, `run check`, then rebuild (see [Tasks](07-tasks.md)).
