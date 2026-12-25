# Changelog

All notable changes are listed here, newest first. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions follow ZeroVer: the major number is always 0, and each release moves one step through `0.y.z-alpha.N`, `-beta.N`, `-rc.N` and `0.y.z`.

## [Unreleased]

## [0.1.0-alpha.1] - 2027-01-02

First release: a NixOS configuration as a flake, built with flake-parts and the dendritic pattern, for a GNOME laptop and a private git server.

### Added

- Two hosts: `workstation` (GNOME, CachyOS kernel, Home Manager) and `server` (headless git server with cgit).
- One module per feature under `modules/`, loaded automatically. Hosts choose features by name, and the `base`, `graphical` and `headless` profiles group the common ones. Per-host settings (system, disks, flake path), users and fonts live in `modules/flake/env.nix`.
- Secrets in `secrets/secrets.yaml`, encrypted with sops and age. Each host decrypts them with its own SSH host key, and `.sops.yaml` decides who can read them.
- Daily automatic upgrades to the newest configuration in the flake, with garbage collection. A host reboots only between 00:00 and 03:00.
- Tasks in `run.toml` for the daily work: `check`, `fmt`, `update`, `rebuild`, `clean`, `maintain`, `secrets`, `lint` and more.
- `nix flake check` evaluates every host and checks the formatting, locally and in CI, next to REUSE, TruffleHog and commitlint.
- Documentation: applying a host from a fresh install, guides for programs, hosts, secrets and the server, and a reference for hosts, `env.nix`, tasks, secrets and modules.

### Security

- The server is reachable only over Tailscale: SSH and cgit are closed on every other interface, and SSH accepts keys only.
- Commit hooks refuse an unencrypted copy of the secrets and scan each commit with TruffleHog.
