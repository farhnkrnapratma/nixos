# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  perSystem =
    { pkgs, inputs', ... }:
    {
      devShells.default = pkgs.mkShellNoCC {
        nativeBuildInputs = with pkgs; [
          inputs'.easyutils.packages.default
          reuse
          sops
          ssh-to-age
          shfmt
          shellcheck
        ];
      };
    };
}
