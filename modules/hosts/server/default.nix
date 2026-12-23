# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ config, ... }:
{
  flake.modules.nixos.server = {
    imports = with config.flake.modules.nixos; [
      headless
      git_server
      fkp
    ];
  };
}
