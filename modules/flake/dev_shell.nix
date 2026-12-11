# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  perSystem =
    { pkgs, ... }:
    {
      devShells.default = pkgs.mkShellNoCC {
        nativeBuildInputs = with pkgs; [
          just
          reuse
          shfmt
          shellcheck
        ];
      };
    };
}
