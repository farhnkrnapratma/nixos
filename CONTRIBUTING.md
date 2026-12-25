<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Contributing

Everyone taking part in this project follows the [Code of Conduct](CODE_OF_CONDUCT.md).

This is a personal NixOS configuration, so changes are mostly made by its owner. Fixes and suggestions are still welcome.

## Setup

You need Nix with flakes enabled and [Bun](https://bun.sh) for the commit tooling.

```sh
bun install    # commitlint and the git hooks
nix develop    # the development shell
```

## Check

```sh
nix fmt          # format
nix flake check  # formatting and evaluation of every host
```

`secrets/secrets.yaml` is encrypted with [sops](https://github.com/getsops/sops); edit it with `run secrets`, never by hand. The hooks refuse a copy that is not encrypted. Who can decrypt it is set in `.sops.yaml`.

## Layout

```text
flake.nix         inputs and outputs
modules/hosts/    one directory per machine
modules/          shared modules: profiles, programs, desktop, hardware, networking, system, users, home
secrets/          secrets.yaml, encrypted with sops
```

## Submitting changes

- Branch from `develop` as `feature/<name>` or `bugfix/<name>`. The repository uses [git-flow-next](https://git-flow.sh/), and `main` only receives releases and hotfixes.
- Write commit messages in the [Conventional Commits](https://www.conventionalcommits.org) format and sign them off with `git commit -s`. The `commit-msg` hook checks both.
- Keep `nix flake check` passing.

## Reporting security issues

Do not open a public issue for a vulnerability. See [SECURITY.md](SECURITY.md).
