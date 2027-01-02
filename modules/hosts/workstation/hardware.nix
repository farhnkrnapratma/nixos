# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ inputs, env, ... }:
let
  part = env.hosts.workstation.part;
in
{
  flake.modules.nixos.workstation =
    { modulesPath, ... }:
    {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
        inputs.nixos-hardware.nixosModules.lenovo-thinkpad-t480s
      ];
      boot.initrd.availableKernelModules = [ "nvme" ];
      fileSystems = {
        "/boot" = {
          device = part.boot;
          fsType = "vfat";
          mountPoint = "/boot";
          autoFormat = true;
          options = [
            "noatime"
            "nodev"
            "nosuid"
            "noexec"
            "umask=0077"
          ];
        };
        "/" = {
          device = part.mapper;
          fsType = "ext4";
          encrypted = {
            enable = true;
            blkDev = part.root;
            label = part.luks;
          };
          options = [
            "noatime"
            "errors=remount-ro"
          ];
        };
      };
    };
}
