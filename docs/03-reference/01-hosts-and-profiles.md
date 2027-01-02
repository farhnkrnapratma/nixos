<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Hosts and profiles

Every host and profile in the flake, and what each one includes. Build a host with `.#<name>`, for example `sudo nixos-rebuild switch --flake .#workstation`.

## Hosts

| Host | Purpose | Imports | Upgrades from |
| --- | --- | --- | --- |
| `workstation` | The laptop: GNOME, CachyOS kernel, full Home Manager setup | `graphical gnome kernel_cachyos fkp fkp_home` | `git+https://github.com/farhnkrnapratma/nixos?ref=main` |
| `server` | A headless VirtualBox VM: git server and cgit, reachable only over Tailscale | `headless git_server tailscale nix_github_token fkp` | `git+https://github.com/farhnkrnapratma/nixos?ref=main` |

Both are `x86_64-linux` with `system.stateVersion = "26.11"`. Check a value with `nix eval`:

```sh
nix eval --raw .#nixosConfigurations.server.config.system.autoUpgrade.flake
```

Output:

```text
git+https://github.com/farhnkrnapratma/nixos?ref=main
```

### workstation

- Disks are LUKS-encrypted; partition paths come from `env.hosts.workstation.part`.
- The CachyOS kernel comes prebuilt from the `cache.lantian.pub` binary cache.
- `fkp_home` is the user's Home Manager setup (shell, editor, git and signing key, GPG keys).
- Upgrades come from GitHub `main`, like the server, and never reboot the laptop; reboot it yourself after a kernel change.

### server

- SSH (22) and cgit (80) are open only on the `tailscale0` interface; `services.openssh.openFirewall = false`.
- Upgrades come from GitHub `main`, so a change to the configuration reaches the server only after release. nixpkgs moves daily to the newest nixpkgs-unstable.
- `fkp` without `fkp_home`: no user Home Manager setup, to keep the VM small.

## Profiles

A profile is a set of features a host starts from.

| Profile | Includes |
| --- | --- |
| `base` | NixOS: `auto_upgrade boot documentation environment firewall home_manager locale networking nix nixpkgs resolved security sops users zram`. Home Manager: `aria2 bat bun claude_code editorconfig eza fastfetch fish gh git gpg ssh starship uv vim xdg zoxide`, plus the packages `codex file github-copilot-cli shellcheck shfmt` and easyutils |
| `graphical` | `base` + `audio cloudflare_warp fonts network_manager nix_ld`, and the `graphical` Home Manager apps (Firefox, Ghostty, VSCodium, …). The desktop (`gnome` or `cosmic`) is chosen by the host |
| `headless` | `base` + OpenSSH with keys only (no passwords, no root login); passwordless `sudo` for `wheel` users; the `git` and `vim` packages |

## Automatic upgrades

Every host imports `auto_upgrade` through `base`:

| Setting | Value |
| --- | --- |
| Schedule | Daily, with a fixed random delay of up to 10 minutes |
| Source | `env.hosts.<name>.flake` |
| Packages | The newest nixpkgs-unstable channel that Hydra has built (`--override-input nixpkgs`), not the nixpkgs in `flake.lock`; the other inputs stay as locked |
| Operation | `switch --refresh`; the lock file is not written |
| Reboot | Only between 00:00 and 03:00, and never on a host with the `graphical` profile, which waits for its user |
| Garbage collection | After each upgrade |

## See also

- [Add a host](../02-guides/02-add-a-host.md)
- [env.nix](02-env-nix.md)

---

← [Troubleshooting](../02-guides/08-troubleshooting.md) · [Index](../README.md) · [env.nix](02-env-nix.md) →
