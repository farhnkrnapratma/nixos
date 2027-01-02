<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# env.nix

`modules/flake/env.nix` holds the plain, non-secret values that more than one module needs. Every module receives them as the `env` argument. Secrets are not here; see [Secrets](04-secrets.md).

## `env.hosts.<name>`

One entry per host. `modules/flake/hosts.nix` turns each entry into `nixosConfigurations.<name>` and sets its hostname, platform and state version.

| Key | Type | Example | Description |
| --- | --- | --- | --- |
| `system` | string | `"x86_64-linux"` | The platform |
| `state_version` | string | `"26.11"` | `system.stateVersion`; do not change it after install |
| `domain` | string | `"home.arpa"` | `networking.domain` |
| `flake` | string | `"git+https://github.com/farhnkrnapratma/nixos?ref=main"` | Where the host auto-upgrades from: a `git+https` URL, not `github:`, which uses the rate-limited GitHub API |
| `part.boot` | string | `"/dev/disk/by-partlabel/EFI"` | EFI partition (workstation only) |
| `part.root` | string | `"/dev/disk/by-uuid/…"` | LUKS partition (workstation only) |
| `part.luks` | string | `"luks"` | LUKS mapping name (workstation only) |
| `part.mapper` | string | `"/dev/mapper/luks"` | Opened root device (workstation only) |

## `env.users.<name>`

| Key | Type | Example | Description |
| --- | --- | --- | --- |
| `desc` | string | `"Farhan Kurnia Pratama"` | Full name |
| `uid` | int | `1000` | User id |
| `editor` | string | `"codium --wait"` | `$EDITOR` |
| `ssh_keys` | list of strings | `[ "ssh-ed25519 AAAA…" ]` | Keys allowed to log in |
| `state_version` | string | `"26.11"` | Home Manager `home.stateVersion` |
| `path.home` | path | `"/home/fkp"` | Home directory |
| `path.projects` | path | `"/home/fkp/Projects"` | Projects directory |
| `path.flake` | path | `"/home/fkp/Projects/nixos"` | This flake's checkout |

## `env.defaults.fonts`

| Key | Value |
| --- | --- |
| `sans` | `Noto Sans` |
| `serif` | `Noto Serif` |
| `mono` | `JetBrains Mono` |
| `emoji` | `Noto Color Emoji` |
| `nerd` | `JetBrainsMono Nerd Font` |

## Example: read a value

```sh
nix eval --raw .#nixosConfigurations.workstation.config.networking.hostName
```

Output:

```text
workstation
```

## See also

- [Add a host](../02-guides/02-add-a-host.md)

---

← [Hosts and profiles](01-hosts-and-profiles.md) · [Index](../README.md) · [Tasks](03-tasks.md) →
