# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ config, ... }:
{
  flake.modules.nixos.nixed = {
    imports = with config.flake.modules.nixos; [
      workstation
      gnome
      kernel_cachyos
      farhan
    ];
  };
}
