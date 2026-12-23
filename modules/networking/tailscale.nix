# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

# Tailscale with Tailscale SSH. The first login is manual: sudo tailscale up --ssh
{
  flake.modules.nixos.tailscale = {
    services.tailscale = {
      enable = true;
      # UDP port for direct connections instead of relays.
      openFirewall = true;
      extraSetFlags = [ "--ssh" ];
    };
  };
}
