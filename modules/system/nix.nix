# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  flake.modules.nixos.nix = {
    nix = {
      enable = true;
      checkAllErrors = true;
      checkConfig = true;
      settings = {
        auto-optimise-store = true;
        experimental-features = [
          "nix-command"
          "flakes"
        ];
      };
      gc = {
        automatic = true;
        dates = "daily";
        persistent = true;
        randomizedDelaySec = "10min";
      };
      optimise = {
        automatic = true;
        dates = "daily";
        persistent = true;
        randomizedDelaySec = "10min";
      };
    };
  };
}
