<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Disclaimer and risks

What you accept by using this configuration, and how to reduce the risk.

## No warranty

This configuration is provided "as is", without warranty of any kind, express or implied, including the warranties of merchantability, fitness for a particular purpose and non-infringement. The author is not liable for damage from its use or misuse, including:

- data loss or corruption;
- a system that fails to boot, or becomes unstable;
- security problems introduced by third-party components;
- unexpected behavior from experimental features.

There is no obligation to provide support, maintenance, updates or fixes. This does not replace the repository license ([MIT](../../LICENSE-MIT) or [Apache 2.0](../../LICENSE-APACHE)).

## Why it is risky

- **It is someone else's machine.** Hostnames, disk paths, users and SSH keys are the owner's. Applied unchanged, it may not boot your hardware, and it gives the owner's key SSH access.
- **Third-party inputs.** nixpkgs, Home Manager, sops-nix and the CachyOS kernel cache are external; their safety and stability are not guaranteed.
- **Flakes are experimental** in Nix and may change.
- **Automatic upgrades reboot.** Hosts switch daily, and a host without the `graphical` profile may reboot between 00:00 and 03:00.
- **Automatic upgrades take untested packages.** Each host builds with the newest nixpkgs-unstable, which CI has not checked with this configuration. A build that fails leaves the host on its current generation.

## Before you use it

1. Back up important data.
2. Try it in a virtual machine first.
3. Replace the owner's values in [env.nix](../03-reference/02-env-nix.md): users, SSH keys, disk paths, flake location.
4. Read every module a host imports ([Hosts and profiles](../03-reference/01-hosts-and-profiles.md)).

Report problems at <https://github.com/farhnkrnapratma/nixos/issues>.

## See also

- [env.nix](../03-reference/02-env-nix.md): the values to replace before a first switch
- [Apply a host](../01-getting-started/01-apply-a-host.md): a first install, step by step
- [Server access](03-server-access.md): what the server exposes and why

---

← [Server access](03-server-access.md) · [Index](../README.md)
