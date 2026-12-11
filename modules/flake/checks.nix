# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  perSystem =
    { pkgs, ... }:
    {
      checks.envcrypt =
        pkgs.runCommand "envcrypt-tests"
          {
            nativeBuildInputs = with pkgs; [
              bash
              coreutils
              diffutils
              findutils
              gawk
              gnugrep
              gnupg
              gnused
              util-linux
            ];
          }
          ''
            mkdir -p repo/scripts repo/tests
            cp ${../../scripts/envcrypt} repo/scripts/envcrypt
            cp ${../../tests/envcrypt.sh} repo/tests/envcrypt.sh
            bash repo/tests/envcrypt.sh
            touch $out
          '';
    };
}
