# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

# Plain, non-secret settings shared by the modules. Secrets live in
# secrets/secrets.yaml and are decrypted on the host by sops-nix.
{ lib, ... }:
let
  env = {
    defaults.fonts = {
      sans = "Noto Sans";
      mono = "JetBrains Mono";
      serif = "Noto Serif";
      emoji = "Noto Color Emoji";
      nerd = "JetBrainsMono Nerd Font";
    };

    # Every host upgrades itself from the published flake, never a local checkout.
    # git+https, not github:, which uses the GitHub API (60 requests/hour per IP).
    hosts.workstation = {
      system = "x86_64-linux";
      state_version = "26.11";
      domain = "home.arpa";
      flake = "git+https://github.com/farhnkrnapratma/nixos?ref=main";
      part = {
        boot = "/dev/disk/by-partlabel/EFI";
        root = "/dev/disk/by-uuid/402efbd1-5b60-4e97-aac0-c3e69f62774b";
        luks = "luks";
        mapper = "/dev/mapper/luks";
      };
    };

    hosts.server = {
      system = "x86_64-linux";
      state_version = "26.11";
      domain = "home.arpa";
      flake = "git+https://github.com/farhnkrnapratma/nixos?ref=main";
    };

    users.fkp = {
      desc = "Farhan Kurnia Pratama";
      uid = 1000;
      editor = "codium --wait";
      ssh_keys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIXyiYYElwX69guZ44csgQqPUI/wVm832xHgOFzI7Ipa" ];
      state_version = "26.11";
      path = {
        home = "/home/fkp";
        projects = "/home/fkp/Projects";
        flake = "/home/fkp/Projects/nixos";
      };
    };
  };
in
{
  _module.args.env = env;
  systems = lib.unique (lib.mapAttrsToList (_: host: host.system) env.hosts);
}
