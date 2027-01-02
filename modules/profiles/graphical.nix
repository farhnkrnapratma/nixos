# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ config, ... }:
let
  nixos = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.graphical = {
    imports = with nixos; [
      base
      audio
      cloudflare_warp
      fonts
      network_manager
      nix_ld
    ];
    home-manager.sharedModules = [ hm.graphical ];
    # A desktop may have unsaved work open, so it waits for its user to reboot.
    system.autoUpgrade.allowReboot = false;
  };

  flake.modules.homeManager.graphical =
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
