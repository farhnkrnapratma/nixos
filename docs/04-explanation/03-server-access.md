<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Server access

How the `server` host is reached, and why it is closed to everything but Tailscale.

## Only over Tailscale

The server is a VirtualBox VM on the workstation. It has no LAN path and no port forward:

- `services.openssh.openFirewall = false`, and only the `tailscale0` interface allows TCP 22 (SSH) and 80 (cgit).
- `git.fkp.my.id` is a public DNS record pointing at the server's tailnet address. It is not proxied, so it resolves anywhere but only connects from tailnet devices.
- The Tailscale ACL should limit `tag:server` to those two ports for your own devices.

Without Tailscale, the only way in is the VirtualBox console. That is deliberate: a git server holds source code, and one private network is easier to reason about than open ports.

## Logins

- SSH accepts keys only; no passwords, no root login. Tailscale SSH is enabled too.
- `wheel` users get passwordless `sudo`, because there is no password login to protect.
- The login shell is fish; wrap bash syntax in `bash -s` over SSH.

## Upgrades from `main`

The server has no local checkout. It upgrades daily from `git+https://github.com/farhnkrnapratma/nixos?ref=main` (`git+https`, not `github:`, to avoid the GitHub API rate limit). A change to the configuration therefore reaches the server only after it is released to `main`, while nixpkgs moves daily to the newest nixpkgs-unstable; see [Update the server](../02-guides/07-update-the-server.md).

## The VM

| Action | Command (on the workstation) |
| --- | --- |
| Start headless | `VBoxManage startvm NixOS --type headless` |
| Shut down cleanly | `VBoxManage controlvm NixOS acpipowerbutton` |
| State | `VBoxManage showvminfo NixOS --machinereadable \| grep VMState=` |

The VM uses about 4.5 GB of RAM. While it is off, `git.fkp.my.id` is unreachable.

## See also

- [Use the git server](../02-guides/06-use-the-git-server.md)

---

← [How secrets work](02-how-secrets-work.md) · [Index](../README.md) · [Disclaimer and risks](04-disclaimer-and-risks.md) →
