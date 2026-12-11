# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  lib,
  config,
  inputs,
  env,
  ...
}:
{
  flake.nixosConfigurations = lib.mapAttrs (
    name: host:
    inputs.nixpkgs.lib.nixosSystem {
      modules = [
        config.flake.modules.nixos.${name}
        {
          networking.hostName = name;
          nixpkgs.hostPlatform = host.system;
          system.stateVersion = host.state_version;
        }
      ];
    }
  ) env.hosts;
}
