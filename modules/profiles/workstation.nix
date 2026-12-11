# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ config, ... }:
let
  nixos = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.workstation = {
    imports = with nixos; [
      base
      audio
      cloudflare_warp
      fonts
      network_manager
      nix_ld
    ];
    home-manager.sharedModules = [ hm.workstation ];
  };

  flake.modules.homeManager.workstation =
    { pkgs, ... }:
    {
      imports = with hm; [
        equibop
        firefox
        ghostty
        pointer_cursor
        vscodium
      ];
      home.packages = with pkgs; [
        element-desktop
        iotas
        libreoffice
        newsflash
        wl-clipboard
      ];
    };
}
