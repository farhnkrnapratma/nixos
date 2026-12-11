# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ env, ... }:
{
  flake.modules.nixos.networking =
    { config, ... }:
    let
      host = env.hosts.${config.networking.hostName};
    in
    {
      networking = {
        domain = host.domain;
        search = [ host.domain ];
        tempAddresses = "enabled";
        nftables.enable = true;
        timeServers = [
          "0.id.pool.ntp.org"
          "1.id.pool.ntp.org"
          "2.id.pool.ntp.org"
          "3.id.pool.ntp.org"
        ];
      };
    };
}
