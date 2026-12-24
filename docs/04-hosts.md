<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Hosts

Every machine is a folder in `modules/hosts/` plus an entry in `env.hosts`
(`modules/flake/env.nix`). Build one with `.#<name>`, for example
`nixos-rebuild switch --flake .#workstation`.

| Host | Purpose | Starts from | Upgrades from |
| --- | --- | --- | --- |
| `workstation` | The laptop: GNOME desktop, CachyOS kernel, full Home Manager setup | `graphical` | The local checkout (`/home/fkp/Projects/nixos`) |
| `server` | A headless VM: git server and cgit, reachable only over Tailscale | `headless` | The published flake (`git+https://github.com/farhnkrnapratma/nixos?ref=main`) |

## Profiles

| Profile | What it adds |
| --- | --- |
| `base` | Everything every host needs: boot, Nix settings, sops, users, firewall, resolved, zram, locale, daily auto-upgrade, Home Manager, plus the shared CLI tools |
| `graphical` | `base` + audio, fonts, NetworkManager, Cloudflare WARP, nix-ld and desktop apps (Firefox, Ghostty, VSCodium, …). The desktop itself (GNOME or COSMIC) is chosen by the host |
| `headless` | `base` + OpenSSH with keys only (no passwords, no root login), passwordless `sudo` for `wheel`, `git` and `vim` |

## workstation

```nix
imports = [ graphical gnome kernel_cachyos fkp fkp_home ];
```

- Disks are LUKS-encrypted. The partition paths come from `env.hosts.workstation.part`.
- The CachyOS kernel comes prebuilt from the `cache.lantian.pub` binary cache; nothing is compiled locally.
- `fkp_home` is the user's Home Manager setup (shell, editor, git and signing key, GPG keys).
- Before the first switch on a fresh install, give the host access to the secrets: see [Secrets › Adding a host](05-secrets.md#adding-a-host).

## server

```nix
imports = [ headless git_server tailscale nix_github_token fkp ];
```

- SSH (22) and cgit (80) are open only on the `tailscale0` interface. With Tailscale down, the only way in is the VM console.
- Upgrades come from GitHub `main`, so a change reaches the server only after it is released to `main`. See [Server](06-server.md).
- No user Home Manager setup is installed (`fkp`, not `fkp_home`), which keeps the VM small.

## Adding a host

1. Add the host to `env.hosts` in `modules/flake/env.nix`:

   ```nix
   hosts.laptop2 = {
     system = "x86_64-linux";
     state_version = "26.11";
     domain = "home.arpa";
     flake = "/home/fkp/Projects/nixos";
   };
   ```

2. Create `modules/hosts/laptop2/default.nix`:

   ```nix
   { config, ... }:
   {
     flake.modules.nixos.laptop2 = {
       imports = with config.flake.modules.nixos; [ graphical gnome fkp fkp_home ];
     };
   }
   ```

3. Create `modules/hosts/laptop2/hardware.nix` from the machine's
   `nixos-generate-config --show-hardware-config`, written as a
   `flake.modules.nixos.laptop2` module like the existing hosts.
4. Give the host access to the secrets ([Secrets › Adding a host](05-secrets.md#adding-a-host)).
5. Check, then switch on the new machine:

   ```sh
   nix flake check
   sudo nixos-rebuild switch --flake .#laptop2
   ```
