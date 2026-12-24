<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Getting started

## Prerequisites

- [x] NixOS installed on the target system
- [x] Flakes enabled in the Nix configuration:

  ```nix
  {
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
  }
  ```

## Usage

> [!WARNING]
> Please read the [disclaimer](03-disclaimer.md) before continue.

1. Clone the repository:

  ```sh
  git clone https://github.com/farhnkrnapratma/nixos.git <dir_name>
  ```
  ```sh
  cd <dir_name>
  ```

2. Modify the configuration as necessary
3. Give the host access to the secrets. Each host decrypts `secrets/secrets.yaml`
  with its SSH host key, converted to age. sshd does not run, so create the key
  once (skip if `/etc/ssh/ssh_host_ed25519_key` exists):

  ```sh
  sudo ssh-keygen -t ed25519 -N "" -f /etc/ssh/ssh_host_ed25519_key
  ```

  Print its age recipient, add it to `.sops.yaml` under the host's name and
  creation rule, then re-key the secrets from a machine that holds an existing
  key (`~/.config/sops/age/keys.txt`):

  ```sh
  nix shell nixpkgs#ssh-to-age -c ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub
  ```
  ```sh
  run secrets updatekeys
  ```

  > [!IMPORTANT]
  > Do this before the first switch. Without it the host cannot decrypt the
  > user's password hash.

4. Validate the configuration:
  ```sh
  nixos-rebuild dry-build --flake .#<host_name>
  ```

5. Apply the configuration:
  ```sh
  nixos-rebuild switch --flake .#<host_name>
  ```

## Next steps

- [Hosts](04-hosts.md): what each host includes and how to add one.
- [Secrets](05-secrets.md): editing secrets and giving a new host access.
- [Tasks](07-tasks.md): the `run` shortcuts for checking, formatting and rebuilding.
- [Troubleshooting](08-troubleshooting.md) if a build or switch fails.
