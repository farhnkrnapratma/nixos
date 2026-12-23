# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ config, env, ... }:
let
  name = "fkp";
  user = env.users.${name};
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.${name} =
    { pkgs, config, ... }:
    {
      sops.secrets."${name}/password".neededForUsers = true;

      environment.shells = [ pkgs.fish ];

      users.groups.${name} = {
        inherit name;
        gid = user.uid;
        members = [ name ];
      };

      users.users.${name} = {
        createHome = true;
        description = user.desc;
        expires = "2030-01-01";
        extraGroups = [
          "audio"
          "networkmanager"
          "video"
          "wheel"
        ];
        group = name;
        homeMode = "0700";
        ignoreShellProgramCheck = true;
        hashedPasswordFile = config.sops.secrets."${name}/password".path;
        isNormalUser = true;
        openssh.authorizedKeys.keys = user.ssh_keys;
        shell = pkgs.fish;
        uid = user.uid;
      };
    };

  # Home Manager setup for the account, for hosts with a full user environment.
  flake.modules.nixos."${name}_home" = {
    home-manager.users.${name} = {
      imports = [ hm.base ];

      home = {
        username = name;
        homeDirectory = user.path.home;
        uid = user.uid;
        stateVersion = user.state_version;
        sessionVariables = rec {
          VISUAL = user.editor;
          EDITOR = VISUAL;
          SUDO_EDITOR = VISUAL;
        };
      };

      programs = {
        gh.hosts."github.com".user = "farhnkrnapratma";
        git = {
          settings.user = {
            email = "farhnkrnapratma@gmail.com";
            name = user.desc;
          };
          signing.key = "440D2C6DF110AF257A97C26507723A92A04788B3";
        };
        gpg = {
          publicKeys = [
            {
              text = ''
                -----BEGIN PGP PUBLIC KEY BLOCK-----
                Comment: 440D 2C6D F110 AF25 7A97  C265 0772 3A92 A047 88B3

                xjMEaN5JuxYJKwYBBAHaRw8BAQdAB1TlqzOaNrDPwnuSMCi1Z+xVTYzJwRvWfVUs
                aOzo0JLNNWZhcmhua3JuYXByYXRtYUBnbWFpbC5jb20gPGZhcmhua3JuYXByYXRt
                YUBnbWFpbC5jb20+wpAEExYKADgWIQREDSxt8RCvJXqXwmUHcjqSoEeIswUCaN5J
                uwIbAwULCQgHAgYVCgkICwIEFgIDAQIeAQIXgAAKCRAHcjqSoEeIs6EEAQDOEVH3
                o2jde9hRqj3Re0QSWWI52pfkBQeOxglCnxOO/gEA3jqD2P8qHj78qRTbuU6kKFlc
                3xKEhAUtuAMgADeaIQHOOARo3km7EgorBgEEAZdVAQUBAQdAPzfEZcZDY8L6SDny
                ZmYPYrpKFX0MEl1EtVSP7rMhgx4DAQgHwngEGBYKACAWIQREDSxt8RCvJXqXwmUH
                cjqSoEeIswUCaN5JuwIbDAAKCRAHcjqSoEeIs+qMAQCVMwXPrVB+N+sd6Aeuy/M6
                39OzdAbrpn0jaCKMmxUKTwD9H25DDgCKqeeks+ujCj7kCNttt5AhS9yVsBaRevvB
                sQs=
                =MqeX
                -----END PGP PUBLIC KEY BLOCK-----
              '';
              trust = "ultimate";
            }
            {
              text = ''
                -----BEGIN PGP PUBLIC KEY BLOCK-----
                Comment: A277 1F8B 363C A8E7 6976  7F2F 8F88 1680 9F30 DEAC

                xjMEZ6OoQBYJKwYBBAHaRw8BAQdAfXDhv9qvJsngEsA3MuUVWfmdzx7jno4YOW9u
                Q7LOaILNP2Zhcmhua3JuYXByYXRtYUBwcm90b25tYWlsLmNvbSA8ZmFyaG5rcm5h
                cHJhdG1hQHByb3Rvbm1haWwuY29tPsLAEQQTFgoAgwWCZ6OoQAMLCQcJkI+IFoCf
                MN6sRRQAAAAAABwAIHNhbHRAbm90YXRpb25zLm9wZW5wZ3Bqcy5vcmeQJbXnN+qQ
                zWBPdRpFy12MJKvz8ucfFtCuEPA1VdtrbgMVCggEFgACAQIZAQKbAwIeARYhBKJ3
                H4s2PKjnaXZ/L4+IFoCfMN6sAAA/RAEAjl2QIDK9GJ48mXD9uP1dge1juFp1BlsS
                DEgTXZj0I/YA/RDTXiMn8M8/LhmDeUmNWeOx6HsXhWVmgBbQOk+XpgYKzjgEZ6Oo
                QBIKKwYBBAGXVQEFAQEHQME5UMxUw65JjupY6SZhz+WflufPgr2GzyYH892RJ8YR
                AwEIB8K+BBgWCgBwBYJno6hACZCPiBaAnzDerEUUAAAAAAAcACBzYWx0QG5vdGF0
                aW9ucy5vcGVucGdwanMub3JnK+KgEcPTLFs94wRo8IuFuv6wzZBjq85tV1W5h9eN
                tnoCmwwWIQSidx+LNjyo52l2fy+PiBaAnzDerAAAr8cBAMvnWbny02GHqYFEcDgN
                RG8pI+XJkA7Tz1ybdtT9jdUwAP0bhWp5kF7zAOmL4bYG16jtIa+HUQmqV61ZlfT7
                tA6CAA==
                =Se40
                -----END PGP PUBLIC KEY BLOCK-----
              '';
              trust = "ultimate";
            }
          ];
        };
      };
    };
  };
}
