# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

# A machine run over SSH: no desktop, key-only login.
{ config, ... }:
{
  flake.modules.nixos.headless =
    { lib, pkgs, ... }:
    {
      imports = [ config.flake.modules.nixos.base ];

      services.openssh = {
        enable = true;
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
        };
      };

      # Logins are by SSH key only, so sudo needs no password here.
      security.sudo-rs.wheelNeedsPassword = lib.mkForce false;

      environment.systemPackages = with pkgs; [
        git
        vim
      ];
    };
}
