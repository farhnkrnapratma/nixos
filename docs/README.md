<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Documentation

Documentation for this NixOS flake. The overview is the root [README.md](../README.md).

| Page | Covers |
| --- | --- |
| [01-getting-started.md](01-getting-started.md) | Prerequisites, cloning, validating and applying a host |
| [02-structure.md](02-structure.md) | The flake-parts layout, how modules are written, `env.nix`, adding a program |
| [03-disclaimer.md](03-disclaimer.md) | Warranty, risks and what to do before use |
| [04-hosts.md](04-hosts.md) | The `workstation` and `server` hosts, the profiles, adding a host |
| [05-secrets.md](05-secrets.md) | sops and age: who can decrypt, what's stored, editing, adding a host, rotating |
| [06-server.md](06-server.md) | The git server: reaching it over Tailscale, repos, cgit, upgrades, the VM |
| [07-tasks.md](07-tasks.md) | Every `run` task and a typical change |
| [08-troubleshooting.md](08-troubleshooting.md) | Rate limits, stale upgrades, secrets that won't decrypt, DNS, SSH quirks |
