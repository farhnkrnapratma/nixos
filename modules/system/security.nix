# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  flake.modules.nixos.security = {
    security = {
      protectKernelImage = true;
      sudo-rs = {
        enable = true;
        execWheelOnly = true;
        wheelNeedsPassword = true;
        extraConfig = ''
          Defaults pwfeedback
          Defaults timestamp_timeout=25
        '';
      };
    };
  };
}
