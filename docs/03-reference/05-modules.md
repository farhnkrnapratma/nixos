<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Modules

Where everything lives. Every `.nix` file under `modules/` is loaded automatically and defines one feature under `flake.modules.nixos.<name>` or `flake.modules.homeManager.<name>`.

| Folder | Contents |
| --- | --- |
| `modules/flake/` | Flake plumbing: `env.nix` (shared values), `hosts.nix` (one `nixosConfiguration` per host), `dev_shell.nix`, `formatter.nix` (treefmt: nixfmt, nixf-diagnose), `flake_modules.nix` |
| `modules/hosts/<name>/` | One folder per machine: `default.nix` picks the features, `hardware.nix` describes disks and firmware |
| `modules/profiles/` | `base`, `graphical`, `headless` ([Hosts and profiles](01-hosts-and-profiles.md#profiles)) |
| `modules/desktop/` | `gnome`, `cosmic` |
| `modules/system/` | `auto_upgrade boot documentation environment fonts home_manager kernel_cachyos locale nix nix_github_token nix_ld nixpkgs security sops users zram` |
| `modules/networking/` | `cloudflare_warp firewall networking network_manager resolved tailscale` |
| `modules/hardware/` | `audio` |
| `modules/services/` | `git_server` |
| `modules/programs/` | `aria2 bat bun claude_code equibop eza fastfetch firefox fish gh ghostty git gpg ssh starship uv vim vscodium zoxide` |
| `modules/home/` | Home Manager settings that are not a program: `editorconfig pointer_cursor xdg` |
| `modules/users/` | `fkp` (the account) and `fkp_home` (its Home Manager setup) |
| `secrets/secrets.yaml` | Secrets, encrypted with sops ([Secrets](04-secrets.md)) |

Other files at the root: `flake.nix` (inputs and outputs), `run.toml` ([Tasks](03-tasks.md)), `.sops.yaml` (recipients), `.githooks/` (commit hooks).

## See also

- [The dendritic layout](../04-explanation/01-dendritic-layout.md)

---

← [Secrets](04-secrets.md) · [Index](../README.md) · [The dendritic layout](../04-explanation/01-dendritic-layout.md) →
