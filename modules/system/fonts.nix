# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ env, ... }:
{
  flake.modules.nixos.fonts =
    { pkgs, ... }:
    {
      fonts = {
        packages = with pkgs; [
          noto-fonts
          noto-fonts-cjk-sans
          jetbrains-mono
          nerd-fonts.jetbrains-mono
        ];
        fontconfig.defaultFonts = with env.defaults.fonts; {
          monospace = [ mono ];
          sansSerif = [ sans ];
          serif = [ serif ];
          emoji = [ mono ];
        };
      };
    };
}
