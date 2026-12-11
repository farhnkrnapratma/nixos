# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ config, ... }:
let
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.cosmic =
    { pkgs, ... }:
    {
      services = {
        desktopManager.cosmic = {
          enable = true;
          showExcludedPkgsWarning = false;
          xwayland.enable = true;
        };
        displayManager.cosmic-greeter.enable = true;
      };
      environment.cosmic.excludePackages = with pkgs; [
        cosmic-edit
        cosmic-files
        cosmic-player
        cosmic-store
        cosmic-term
        cosmic-reader
        rygel
      ];
      home-manager.sharedModules = [ hm.cosmic ];
    };

  flake.modules.homeManager.cosmic =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.cosmic-ext-applet-privacy-indicator ];
    };
}
