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
3. Validate the configuration:
  ```sh
  nixos-rebuild dry-build --flake .#<host_name>
  ```

4. Apply the configuration:
  ```sh
  nixos-rebuild switch --flake .#<host_name>
  ```
