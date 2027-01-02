<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# ❄️ My NixOS Flake

My NixOS configuration as a flake: a GNOME laptop and a private git server, built with [flake-parts](https://flake.parts) and the [dendritic pattern](https://github.com/mightyiam/dendritic). Useful as a reference if you are structuring your own flake.

[![Conventional Commits](https://img.shields.io/badge/Conventional_Commits-1.0.0-fe5196?logo=conventionalcommits&logoColor=white)](https://www.conventionalcommits.org) [![Built with Nix](https://img.shields.io/badge/built_with-Nix-5277C3?logo=nixos&logoColor=white)](https://nixos.org) ![License](https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0-blue)

> [!WARNING]
> Provided as is, without warranty. Read [Disclaimer and risks](docs/04-explanation/04-disclaimer-and-risks.md) before using it.

```sh
nix eval --json .#nixosConfigurations --apply builtins.attrNames
```

Output:

```json
["server","workstation"]
```

## Quick start

```sh
git clone https://github.com/farhnkrnapratma/nixos.git
cd nixos
nix flake check
nixos-rebuild dry-build --flake .#<host>
sudo nixos-rebuild switch --flake .#<host>
```

`<host>` is a host name from [Hosts and profiles](docs/03-reference/01-hosts-and-profiles.md): `server` or `workstation`, for example `nixos-rebuild dry-build --flake .#server`.

Before the first switch on a new machine, give it access to the secrets: follow [Apply a host](docs/01-getting-started/01-apply-a-host.md).

## Features

- **One file per feature:** every module under `modules/` loads automatically; hosts pick features by name.
- **Two hosts:** `workstation` (GNOME, CachyOS kernel, Home Manager) and `server` (headless git server with cgit).
- **Secrets in git, safely:** sops and age, decrypted on each host with its own SSH host key.
- **Self-updating:** every host switches daily to the newest `main` with the newest nixpkgs-unstable; the server reboots only at night, and a desktop never reboots by itself.
- **Private by default:** the server is reachable only over Tailscale, with key-only SSH.
- **Checked:** `nix flake check` evaluates every host and the formatting, locally and in CI.

## Documentation

[docs/README.md](docs/README.md) lists every page. The main sections:

- [Getting started](docs/01-getting-started/01-apply-a-host.md): apply a host from a fresh install.
- [Guides](docs/README.md#guides): add a program or a host, manage secrets, use and update the server.
- [Reference](docs/README.md#reference): hosts and profiles, `env.nix`, tasks, secrets, modules.
- [Explanation](docs/README.md#explanation): the layout, how secrets work, server access.

## Contributing, security and license

- Contributing: see [CONTRIBUTING.md](CONTRIBUTING.md).
- Code of conduct: everyone taking part follows the [Code of Conduct](CODE_OF_CONDUCT.md).
- Security: report vulnerabilities privately; see [SECURITY.md](SECURITY.md).
- License: [MIT](LICENSE-MIT) or [Apache 2.0](LICENSE-APACHE), at your option.
- Contact: [fkp.my.id](https://fkp.my.id) · [contact@fkp.my.id](mailto:contact@fkp.my.id) · `@farhnkrnapratma` on Matrix and Libera.Chat.
