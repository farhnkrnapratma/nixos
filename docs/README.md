<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Documentation

Everything about this NixOS flake: how to apply it, how to change it, what it contains and why it is built this way. New here? Start with [Apply a host](01-getting-started/01-apply-a-host.md).

## Getting started

| Page | Use this when |
| --- | --- |
| [Apply a host](01-getting-started/01-apply-a-host.md) | You want a machine running one of the hosts, from a fresh NixOS install |

## Guides

| Page | Use this when |
| --- | --- |
| [Add a program](02-guides/01-add-a-program.md) | A package should be installed and configured by the flake |
| [Add a host](02-guides/02-add-a-host.md) | You are installing the flake on a new machine |
| [Edit a secret](02-guides/03-edit-a-secret.md) | You need to change or add a value in `secrets/secrets.yaml` |
| [Give a host access to the secrets](02-guides/04-give-a-host-access-to-secrets.md) | A new host must decrypt the secrets (before its first switch) |
| [Rotate a secret](02-guides/05-rotate-a-secret.md) | A token, auth key or password must be replaced |
| [Use the git server](02-guides/06-use-the-git-server.md) | You want to create, push or clone a repository on the server |
| [Update the server](02-guides/07-update-the-server.md) | A released change should reach the server now |
| [Troubleshooting](02-guides/08-troubleshooting.md) | Something fails and you want the fix |

## Reference

| Page | Use this when |
| --- | --- |
| [Hosts and profiles](03-reference/01-hosts-and-profiles.md) | You need to know what a host or profile includes, or how upgrades run |
| [env.nix](03-reference/02-env-nix.md) | You need a key in the shared settings file |
| [Tasks](03-reference/03-tasks.md) | You want the `run` shortcut for a job |
| [Secrets](03-reference/04-secrets.md) | You need to know what is stored and who can decrypt it |
| [Modules](03-reference/05-modules.md) | You are looking for the file that defines a feature |

## Explanation

| Page | Use this when |
| --- | --- |
| [The dendritic layout](04-explanation/01-dendritic-layout.md) | You want to understand why modules load automatically but are imported by name |
| [How secrets work](04-explanation/02-how-secrets-work.md) | You want to understand sops, age and the order of steps for a new host |
| [Server access](04-explanation/03-server-access.md) | You want to know why the server is reachable only over Tailscale |
| [Disclaimer and risks](04-explanation/04-disclaimer-and-risks.md) | Before you use this configuration on your own machine |

Contributor material (setup, checks, commit rules) is in [CONTRIBUTING.md](../CONTRIBUTING.md).
