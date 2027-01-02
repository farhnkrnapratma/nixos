# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  flake.modules.homeManager.fastfetch = {
    programs.fastfetch = {
      enable = true;
      settings = {
        logo.source = "nixos";
        logo.padding.left = 2;
        display.color = "cyan";
        display.separator = ": ";
        modules = [
          "title"
          "separator"
          "os"
          "kernel"
          "shell"
          "initsystem"
          "packages"
          "uptime"
          "break"
          "colors"
        ];
      };
    };
  };
}
