# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  flake.modules.homeManager.gpg =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    {
      services.gpg-agent = lib.mkIf config.programs.gpg.enable rec {
        enable = true;
        enableFishIntegration = config.programs.fish.enable;
        enableSshSupport = true;
        defaultCacheTtl = 3600;
        defaultCacheTtlSsh = defaultCacheTtl;
        extraConfig = ''
          allow-loopback-pinentry
        '';
        grabKeyboardAndMouse = false;
        maxCacheTtl = 7200;
        maxCacheTtlSsh = maxCacheTtl;
        noAllowExternalCache = true;
        pinentry.package = pkgs.pinentry-curses;
        verbose = true;
      };

      programs.gpg = {
        enable = true;
        settings = {
          use-agent = true;
          pinentry-mode = "ask";
        };
      };
    };
}
