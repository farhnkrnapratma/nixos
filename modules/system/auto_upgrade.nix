# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ lib, env, ... }:
{
  flake.modules.nixos.auto_upgrade =
    { config, ... }:
    {
      system.autoUpgrade = {
        enable = true;
        dates = "daily";
        fixedRandomDelay = true;
        flake = env.hosts.${config.networking.hostName}.flake;
        operation = "switch";
        upgrade = false;
        # The newest nixpkgs-unstable that Hydra has built, not the one in flake.lock.
        flags = [
          "--override-input"
          "nixpkgs"
          "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.xz"
        ];
        runGarbageCollection = true;
        randomizedDelaySec = "10min";
        allowReboot = lib.mkDefault true;
        rebootWindow = {
          lower = "00:00";
          upper = "03:00";
        };
      };
    };
}
