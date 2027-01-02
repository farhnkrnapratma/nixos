# Changelog

All notable changes are listed here, newest first. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions follow [SemVer 2.0.0](https://semver.org/spec/v2.0.0.html), and each release moves one step through `X.Y.Z-alpha.YYYYMMDD.N`, `-beta.YYYYMMDD.N`, `-rc.YYYYMMDD.N` and `X.Y.Z`, where `YYYYMMDD` is the tag's day (Asia/Jakarta) and `N` starts at 1 each day.

## [Unreleased]

## [0.1.0-alpha.20270104.1] - 2027-01-04

First release: a NixOS configuration as a flake, built with flake-parts and the dendritic pattern, for a GNOME laptop and a private git server.

### Added

- Two hosts: `workstation` (GNOME, CachyOS kernel, Home Manager) and `server` (headless git server with cgit).
- One module per feature under `modules/`, loaded automatically. Hosts choose features by name, and the `base`, `graphical` and `headless` profiles group the common ones. Per-host settings (system, disks, flake path), users and fonts live in `modules/flake/env.nix`.
- Secrets in `secrets/secrets.yaml`, encrypted with sops and age. Each host decrypts them with its own SSH host key, and `.sops.yaml` decides who can read them.
- Daily automatic upgrades of every host from the published `main` with the newest nixpkgs-unstable, with garbage collection. The server reboots only between 00:00 and 03:00, and a desktop never reboots by itself.
- Tasks in `run.toml` for the daily work: `check`, `fmt`, `update`, `rebuild`, `clean`, `maintain`, `secrets`, `lint` and more. `run update` commits an updated `flake.lock` to `develop` and pushes it once `nix flake check` passes.
- `nix flake check` evaluates every host, checks the formatting, pins key host settings and tests `run update`, locally and in CI, next to REUSE, TruffleHog and commitlint.
- Documentation: applying a host from a fresh install, guides for programs, hosts, secrets and the server, and a reference for hosts, `env.nix`, tasks, secrets and modules.
- Protection for the server and the secrets: the server is reachable only over Tailscale, with SSH and cgit closed on every other interface and SSH accepting keys only, and commit hooks refuse an unencrypted copy of the secrets and scan each commit with TruffleHog.
