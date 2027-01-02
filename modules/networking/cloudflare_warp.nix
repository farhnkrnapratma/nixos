# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  flake.modules.nixos.cloudflare_warp = {
    services.cloudflare-warp.enable = true;
  };
}
