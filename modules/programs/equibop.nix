# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  flake.modules.homeManager.equibop =
    {
      pkgs,
      ...
    }:
    {
      programs.equibop = {
        enable = true;
        equicord.themes."system24.css" = pkgs.fetchurl {
          url = "https://raw.githubusercontent.com/refact0r/system24/9ce574cfaf0b1e698251d8878d98ccf1a190e94f/theme/system24.theme.css";
          hash = "sha256-OqfBug1ftpuC4RFKd5FrZmQHYmKrt77k+Epwy9uJwic=";
        };
      };
    };
}
