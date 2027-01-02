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

## Releasing

Versions follow [SemVer 2.0.0](https://semver.org/spec/v2.0.0.html). Each cycle goes `X.Y.Z-alpha.YYYYMMDD.N` → `-beta.YYYYMMDD.N` → `-rc.YYYYMMDD.N` → `X.Y.Z`, and each release moves exactly one step. `YYYYMMDD` is the tag's calendar day (Asia/Jakarta) and `N` starts at 1 each day, so a second alpha on the same day takes `.2`. A final release tag must fall on a later calendar day (Asia/Jakarta) than the previous release, unless it is a hotfix: the tag message starts with `hotfix:` and the commit comes from a `hotfix/*` branch.

1. On a `release/X.Y.Z` branch, move the `## [Unreleased]` entries of `CHANGELOG.md` under `## [X.Y.Z] - YYYY-MM-DD`, dated the day you tag. Merge it into `main`.
2. Check and push the signed tag: `run release vX.Y.Z`, then `git tag -s vX.Y.Z -m "chore(release): X.Y.Z"` and `git push origin vX.Y.Z`.
3. The `release-gate` job checks the tag against these rules and its signature against `KEYS`, and stores that changelog section as `notes.md`. Create the GitHub release from it: `gh release create vX.Y.Z --verify-tag --notes-file notes.md`, adding `--prerelease` for a version with a `-`.

`run release.test` runs the gate's tests.

To draft the new `CHANGELOG.md` section, run `git cliff --unreleased --tag vX.Y.Z --with-tag-message "<one-paragraph summary>" --prepend CHANGELOG.md` ([git-cliff](https://git-cliff.org) 2.14.2, configured in `cliff.toml`). It sorts `feat`, `perf`, `revert` and `fix` commits under the Keep a Changelog headings. Edit the draft by hand, then update the `[Unreleased]` and new version links at the bottom, which git-cliff does not write. The `changelog` CI job drafts the same section on every push and stores it as the `changelog-preview.md` artifact.

## Reporting security issues

Do not open a public issue for a vulnerability. See [SECURITY.md](SECURITY.md).
