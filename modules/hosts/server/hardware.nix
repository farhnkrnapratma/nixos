# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

# A VirtualBox guest.
{
  flake.modules.nixos.server = {
    boot.initrd.availableKernelModules = [
      "ata_piix"
      "ohci_pci"
      "ehci_pci"
      "ahci"
      "sd_mod"
      "sr_mod"
    ];
    fileSystems = {
      "/" = {
        device = "/dev/disk/by-uuid/e7484a9b-8445-40e9-81f9-6d0019ac765e";
        fsType = "ext4";
      };
      "/boot" = {
        device = "/dev/disk/by-uuid/E7DC-0F3D";
        fsType = "vfat";
        options = [
          "fmask=0077"
          "dmask=0077"
        ];
      };
    };
    virtualisation.virtualbox.guest.enable = true;
  };
}
