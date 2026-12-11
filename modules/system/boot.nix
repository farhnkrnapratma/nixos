# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  flake.modules.nixos.boot = {
    boot = {
      consoleLogLevel = 7;
      loader = {
        efi.canTouchEfiVariables = true;
        systemd-boot = {
          enable = true;
          editor = false;
          consoleMode = "max";
          configurationLimit = 25;
        };
      };
    };
  };
}
