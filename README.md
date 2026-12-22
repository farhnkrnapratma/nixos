<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# ❄️ My NixOS Flake

[![Conventional Commits](https://img.shields.io/badge/Conventional_Commits-1.0.0-fe5196?logo=conventionalcommits&logoColor=white)](https://www.conventionalcommits.org) [![Built with Nix](https://img.shields.io/badge/built_with-Nix-5277C3?logo=nixos&logoColor=white)](https://nixos.org) ![License](https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0-blue)

My NixOS configuration as a flake, built with [flake-parts](https://flake.parts) and the [dendritic pattern](https://github.com/mightyiam/dendritic).

> [!WARNING]
> Provided as is, without warranty. Read the [disclaimer](docs/03-disclaimer.md) before using it.

## Quick start

```sh
git clone https://github.com/farhnkrnapratma/nixos.git
cd nixos
nixos-rebuild dry-build --flake .#<host_name>
nixos-rebuild switch --flake .#<host_name>
```

## Documentation

- [Getting started](docs/01-getting-started.md): prerequisites and applying a host
- [Structure](docs/02-structure.md): where hosts, profiles, desktops and programs live
- [Disclaimer](docs/03-disclaimer.md)

## License

Dual-licensed under [MIT](LICENSE-MIT) or [Apache 2.0](LICENSE-APACHE), at
your option.

## Contact

- Website: [`https://fkp.my.id`](https://fkp.my.id)
- Email: [`contact@fkp.my.id`](mailto:contact@fkp.my.id)
- Matrix: `@farhnkrnapratma` on [`matrix.org`](https://matrix.org)
- IRC: `@farhnkrnapratma` on [`libera.chat`](https://libera.chat)
