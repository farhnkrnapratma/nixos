# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ config, inputs, ... }:
let
  nixos = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.base = {
    imports = with nixos; [
      auto_upgrade
      boot
      documentation
      environment
      firewall
      home_manager
      locale
      networking
      nix
      nixpkgs
      resolved
      security
      sops
      users
      zram
    ];
  };

  flake.modules.homeManager.base =
    { pkgs, ... }:
    {
      imports = with hm; [
        aria2
        bat
        bun
        claude_code
        editorconfig
        eza
        fastfetch
        fish
        gh
        git
        gpg
        ssh
        starship
        uv
        vim
        xdg
        zoxide
      ];
      home = {
        enableNixpkgsReleaseCheck = true;
        preferXdgDirectories = true;
        packages =
          (with pkgs; [
            codex
            file
            github-copilot-cli
            shellcheck
            shfmt
          ])
          ++ [ inputs.easyutils.packages.${pkgs.stdenv.hostPlatform.system}.default ];
      };
    };
}
