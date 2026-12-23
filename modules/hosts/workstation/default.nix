# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ config, ... }:
{
  flake.modules.nixos.workstation = {
    imports = with config.flake.modules.nixos; [
      graphical
      gnome
      kernel_cachyos
      fkp
      fkp_home
    ];
  };
}
