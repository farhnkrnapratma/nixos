# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ config, ... }:
let
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.gnome =
    { pkgs, ... }:
    {
      services = {
        desktopManager.gnome.enable = true;
        displayManager.gdm.enable = true;
        gnome = {
          gnome-keyring.enable = true;
          sushi.enable = true;
        };
      };
      environment.gnome.excludePackages = with pkgs; [
        epiphany
        gnome-connections
        gnome-font-viewer
        gnome-logs
        gnome-maps
        gnome-music
        gnome-tour
        yelp
      ];
      home-manager.sharedModules = [ hm.gnome ];
    };

  flake.modules.homeManager.gnome =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        decibels
        gnome-calculator
        gnome-characters
        gnome-clocks
        gnome-keyring
        libgnome-keyring
        loupe
        nautilus
        papers
        showtime
        yaru-theme
      ];
    };
}
