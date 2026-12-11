# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ env, ... }:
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
        runGarbageCollection = true;
        randomizedDelaySec = "10min";
        allowReboot = true;
        rebootWindow = {
          lower = "00:00";
          upper = "03:00";
        };
      };
    };
}
