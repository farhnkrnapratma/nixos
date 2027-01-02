# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  flake.modules.homeManager.uv = {
    programs.uv = {
      enable = true;
      settings.python-downloads = "manual";
      python = {
        versions = [ "3.13" ];
        default = "3.13";
        prune = true;
      };
      tool.packages = [ "graphifyy[all]" ];
    };
  };
}
