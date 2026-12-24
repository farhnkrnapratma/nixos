<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# The dendritic layout

Why the flake is organized the way it is, and what that means when you change it.

## One file, one feature

The flake uses [flake-parts](https://flake.parts) with the [dendritic pattern](https://github.com/mightyiam/dendritic). Every `.nix` file under `modules/` is a flake-parts module, and all of them are loaded automatically. No file lists the others.

Each file contributes one feature by setting an attribute:

```nix
{
  flake.modules.nixos.tailscale =
    { config, ... }:
    {
      services.tailscale.enable = true;
    };
}
```

- `flake.modules.nixos.<name>` is a NixOS module.
- `flake.modules.homeManager.<name>` is a Home Manager module.

## Loaded is not enabled

Loading a file only *defines* the feature. It becomes part of a machine when a host or profile imports it by name:

```nix
{ config, ... }:
{
  flake.modules.nixos.server = {
    imports = with config.flake.modules.nixos; [ headless git_server tailscale ];
  };
}
```

So adding a file never changes a host by itself, and removing a feature from a host is one line. This is also why `nix flake check` warns that the `modules` output is unchecked: it is a library of features, not something Nix knows how to check.

## Shared values without globals

Values that several modules need (hostnames, users, fonts) live in one place, `modules/flake/env.nix`, and reach every module as the `env` argument. `hosts.nix` reads `env.hosts` to create the `nixosConfigurations`, so a host exists exactly when it has an `env.hosts` entry. See [env.nix](../03-reference/02-env-nix.md).

## Trade-offs

- **Pro:** features are small and independent; a host reads as a list of what it includes.
- **Con:** a name used in `imports` is only checked when the host is evaluated. Run `run check` after every change.
- **Con:** you cannot tell from a file alone which hosts use it. Search for its name in `modules/hosts/` and `modules/profiles/`.

## See also

- [Add a program](../02-guides/01-add-a-program.md)
- [Modules](../03-reference/05-modules.md)

---

← [Modules](../03-reference/05-modules.md) · [Index](../README.md) · [How secrets work](02-how-secrets-work.md) →
