<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Add a host

Add a new machine to the flake. Use this before installing the flake on hardware that is not `workstation` or `server`.

## Prerequisites

- NixOS installed on the new machine, so you can generate its hardware configuration.
- The age key that can edit the secrets, on some machine.

## Steps

1. **Describe the host in `env.nix`.** `modules/flake/hosts.nix` creates one `nixosConfigurations.<name>` for every entry in `env.hosts`, so this entry is what makes the host exist. Add it to `modules/flake/env.nix`:

   ```nix
   hosts.laptop2 = {
     system = "x86_64-linux";
     state_version = "26.11";
     domain = "home.arpa";
     flake = "/home/fkp/Projects/nixos";
   };
   ```

   Every key is described in [env.nix](../03-reference/02-env-nix.md). `flake` is where the host upgrades itself from: a local path for a machine you work on, or `git+https://github.com/farhnkrnapratma/nixos?ref=main` for one you don't.

2. **Pick its features** in `modules/hosts/laptop2/default.nix`. Start from a profile (`graphical` or `headless`) and add a desktop and the users:

   ```nix
   { config, ... }:
   {
     flake.modules.nixos.laptop2 = {
       imports = with config.flake.modules.nixos; [
         graphical
         gnome
         fkp
         fkp_home
       ];
     };
   }
   ```

3. **Add its hardware** in `modules/hosts/laptop2/hardware.nix`. On the new machine, print the detected hardware:

   ```sh
   nixos-generate-config --show-hardware-config
   ```

   Copy the body into a `flake.modules.nixos.laptop2` module, the same shape as `modules/hosts/workstation/hardware.nix`.

4. **Check that it evaluates.** The new name must appear next to the existing hosts:

   ```sh
   run fmt
   nix eval --json .#nixosConfigurations --apply builtins.attrNames
   run check
   ```

   Output of the `nix eval` line, before adding the host:

   ```json
   ["server","workstation"]
   ```

   After adding it, the list also contains `"laptop2"`.

5. **Give it access to the secrets**: [Give a host access to the secrets](04-give-a-host-access-to-secrets.md). Do this before the first switch.

6. **Switch** on the new machine:

   ```sh
   sudo nixos-rebuild switch --flake .#laptop2
   ```

## Troubleshooting

- **`error: flake … does not provide attribute 'nixosConfigurations.laptop2'`:** the `env.hosts.laptop2` entry is missing or misspelled.
- **`The option 'fileSystems."/"' … is used but not defined`:** `hardware.nix` is missing or does not set `flake.modules.nixos.laptop2`.

## See also

- [Hosts and profiles](../03-reference/01-hosts-and-profiles.md)
- [env.nix](../03-reference/02-env-nix.md)

---

← [Add a program](01-add-a-program.md) · [Index](../README.md) · [Edit a secret](03-edit-a-secret.md) →
