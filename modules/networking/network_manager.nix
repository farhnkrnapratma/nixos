# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  flake.modules.nixos.network_manager = {
    networking.networkmanager = {
      enable = true;
      dhcp = "internal";
      dns = "systemd-resolved";
      ethernet.macAddress = "random";
      wifi = {
        backend = "iwd";
        macAddress = "random";
        powersave = false;
        scanRandMacAddress = true;
      };
    };
  };
}
