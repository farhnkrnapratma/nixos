# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  flake.modules.nixos.firewall = {
    networking.firewall = {
      enable = true;
      trustedInterfaces = [ "CloudflareWARP" ];
      filterForward = true;
      rejectPackets = false;
      logRefusedConnections = true;
      allowPing = true;
      pingLimit = "2/second burst 5 packets";
      checkReversePath = "loose";
      logReversePathDrops = true;
    };
  };
}
