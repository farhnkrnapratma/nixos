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

## Releasing

Versions follow ZeroVer: the major number is always 0, so there is never a `1.0.0`. Each cycle goes `0.y.z-alpha.N` → `-beta.N` → `-rc.N` → `0.y.z`, and each release moves exactly one step. A release tag must fall on a later calendar day (Asia/Jakarta) than the previous one, unless it is a hotfix: the tag message starts with `hotfix:` and the commit comes from a `hotfix/*` branch.

1. On a `release/X.Y.Z` branch, move the `## [Unreleased]` entries of `CHANGELOG.md` under `## [X.Y.Z] - YYYY-MM-DD`, dated the day you tag. Merge it into `main`.
2. Check and push the signed tag: `run release vX.Y.Z`, then `git tag -s vX.Y.Z -m "chore(release): X.Y.Z"` and `git push origin vX.Y.Z`.
3. The `release-gate` job checks the tag against these rules and its signature against `KEYS`, and stores that changelog section as `notes.md`. Create the GitHub release from it: `gh release create vX.Y.Z --verify-tag --notes-file notes.md`, adding `--prerelease` for a version with a `-`.

`run release.test` runs the gate's tests.

## Reporting security issues

Do not open a public issue for a vulnerability. See [SECURITY.md](SECURITY.md).
