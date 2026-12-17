<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Contributing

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
nix flake check  # formatting, evaluation of every host, and the script tests
```

`secrets/env.toml` is encrypted with `scripts/envcrypt`. Never commit it decrypted: the hooks refuse a plaintext copy, and `scripts/envcrypt --status` shows its state.

## Layout

```
flake.nix         inputs and outputs
modules/hosts/    one directory per machine
modules/          shared modules: profiles, programs, desktop, hardware, networking, system, users, home
scripts/          envcrypt and other helpers
tests/            script tests run by nix flake check
```

## Submitting changes

- Branch from `develop` as `feature/<name>` or `bugfix/<name>`. The repository uses [git-flow-next](https://git-flow.sh/), and `main` only receives releases and hotfixes.
- Write commit messages in the [Conventional Commits](https://www.conventionalcommits.org) format and sign them off with `git commit -s`. The `commit-msg` hook checks both.
- Keep `nix flake check` passing.

## Reporting security issues

Do not open a public issue for a vulnerability. See [SECURITY.md](SECURITY.md).
