<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Server

The `server` host is a headless NixOS VM (VirtualBox on the workstation) that
runs a private git server. It is reachable only over Tailscale.

## Reaching it

- Join the same tailnet, then use `git.fkp.my.id`. The DNS record points at the
  server's tailnet address and is not proxied, so it only works from tailnet
  devices.
- SSH uses keys only (`ssh fkp@git.fkp.my.id`). Tailscale SSH is enabled too.
- cgit, a read-only web view, is at `http://git.fkp.my.id/` over the tailnet.

Check the connection:

```sh
tailscale status            # the server appears as "server", tagged
ssh fkp@git.fkp.my.id hostname
```

## Using the git server

Repositories are bare repos in `/srv/git`, owned by the `git` user, whose shell
is `git-shell`. Clone and push over SSH; cgit shows them but doesn't serve clones.

Create a repository and push an existing project:

```sh
ssh fkp@git.fkp.my.id 'sudo -u git git init --bare -b main /srv/git/project.git'
git remote add origin git@git.fkp.my.id:project.git
git push -u origin --all
git push origin --tags
```

Clone it elsewhere:

```sh
git clone git@git.fkp.my.id:project.git
```

Set the description and owner that cgit shows:

```sh
ssh fkp@git.fkp.my.id 'sudo -u git git -C /srv/git/project.git config gitweb.description "Short description"'
ssh fkp@git.fkp.my.id 'sudo -u git git -C /srv/git/project.git config gitweb.owner "fkp"'
```

## Changing the server

The server builds itself from GitHub `main`, not from a local checkout:

1. Change the modules, then release to `main` as usual (feature → develop → release → main).
2. Either wait for the daily auto-upgrade (randomized; reboots only between
   00:00 and 03:00 when a reboot is needed), or apply it now:

   ```sh
   ssh fkp@git.fkp.my.id 'sudo nixos-rebuild switch --refresh --flake "git+https://github.com/farhnkrnapratma/nixos?ref=main#server"'
   ```

   `--refresh` matters: without it Nix may reuse a cached copy of `main` and
   rebuild the old configuration.

To test a change before it reaches `main`, push a branch and build that ref
instead (`?ref=feature/my-change`).

> [!NOTE]
> The login shell is fish. Wrap bash syntax in `bash -s` when running it over
> SSH: `ssh fkp@git.fkp.my.id bash -s <<'EOF' ... EOF`.

## The VM

| Action | Command (on the workstation) |
| --- | --- |
| Start headless | `VBoxManage startvm NixOS --type headless` |
| Shut down cleanly | `VBoxManage controlvm NixOS acpipowerbutton` |
| State | `VBoxManage showvminfo NixOS --machinereadable \| grep VMState=` |

The VM uses about 4.5 GB of RAM while it runs. While it is off,
`git.fkp.my.id` is unreachable.

## Firewall and access

- `services.openssh.openFirewall = false`, and only `tailscale0` allows TCP 22 and 80.
- The Tailscale ACL should limit `tag:server` to those two ports for your devices.
- There is no LAN or port-forward path; without Tailscale, use the VirtualBox console.
