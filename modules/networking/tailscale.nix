# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

# Tailscale with Tailscale SSH. The host joins the tailnet on its own with a
# tagged auth key kept in secrets/secrets.yaml (tailscale/authkey).
{
  flake.modules.nixos.tailscale =
    { config, ... }:
    {
      sops.secrets."tailscale/authkey" = { };

      services.tailscale = {
        enable = true;
        authKeyFile = config.sops.secrets."tailscale/authkey".path;
        extraUpFlags = [ "--ssh" ];
        # UDP port for direct connections instead of relays.
        openFirewall = true;
      };
    };
}
