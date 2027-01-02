# SPDX-FileCopyrightText: 2027 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ lib, config, ... }:
let
  host = name: config.flake.nixosConfigurations.${name}.config;
  expected = {
    "workstation upgrades from GitHub main" =
      (host "workstation").system.autoUpgrade.flake
      == "git+https://github.com/farhnkrnapratma/nixos?ref=main";
    "workstation never reboots by itself" = !(host "workstation").system.autoUpgrade.allowReboot;
    "server reboots in its window" =
      (host "server").system.autoUpgrade.allowReboot
      &&
        (host "server").system.autoUpgrade.rebootWindow == {
          lower = "00:00";
          upper = "03:00";
        };
    "fkp never expires" = (host "workstation").users.users.fkp.expires == null;
    "every host upgrades to the newest nixpkgs-unstable" = lib.all (
      name:
      lib.take 3 (host name).system.autoUpgrade.flags == [
        "--override-input"
        "nixpkgs"
        "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.xz"
      ]
    ) (lib.attrNames config.flake.nixosConfigurations);
  };
  failed = lib.attrNames (lib.filterAttrs (_: ok: !ok) expected);
in
{
  perSystem =
    { pkgs, ... }:
    {
      checks.update_script =
        pkgs.runCommand "update-script"
          {
            nativeBuildInputs = [ pkgs.git ];
            src = lib.fileset.toSource {
              root = ../..;
              fileset = lib.fileset.unions [
                ../../scripts/update.sh
                ../../tests/update.sh
              ];
            };
          }
          ''
            bash $src/tests/update.sh
            touch $out
          '';
      checks.host_settings = pkgs.runCommand "host-settings" { } (
        if failed == [ ] then
          "touch $out"
        else
          ''
            echo "host settings differ: ${lib.concatStringsSep "; " failed}" >&2
            exit 1
          ''
      );
    };
}
