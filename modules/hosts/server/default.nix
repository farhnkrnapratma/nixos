# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ config, ... }:
{
  flake.modules.nixos.server = {
    imports = with config.flake.modules.nixos; [
      headless
      git_server
      tailscale
      nix_github_token
      fkp
    ];

    # Reachable only through the tailnet: SSH and cgit are closed on every
    # other interface. Without Tailscale, the only way in is the console.
    services.openssh.openFirewall = false;
    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [
      22
      80
    ];
  };
}
