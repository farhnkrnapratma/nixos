<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Structure

Built with [flake-parts](https://flake.parts) and the
[dendritic pattern](https://github.com/mightyiam/dendritic): every file in
`modules/` is loaded automatically, and each one adds a single feature.

| Folder | What's inside |
| --- | --- |
| `modules/hosts/` | One folder per machine |
| `modules/users/` | User accounts |
| `modules/profiles/` | Feature sets: `base`, `graphical`, `headless` |
| `modules/desktop/` | Desktops: GNOME, COSMIC |
| `modules/programs/` | Apps and CLI tools |
| `modules/system/`, `networking/`, `hardware/` | System settings |
| `modules/flake/env.nix` | Shared settings: hosts, users, fonts |
| `secrets/secrets.yaml` | Secrets, encrypted with sops and decrypted on the host by sops-nix |

To add a host, desktop, or program, create a new file in the matching folder
and import it where you need it.
