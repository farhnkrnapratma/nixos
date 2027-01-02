# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  flake.modules.homeManager.zoxide =
    {
      config,
      ...
    }:
    {
      programs.zoxide = {
        enable = true;
        enableFishIntegration = config.programs.fish.enable;
        options = [ "--cmd cd" ];
      };
    };
}
