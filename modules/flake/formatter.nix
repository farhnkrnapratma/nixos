# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  perSystem.treefmt = {
    projectRootFile = "flake.nix";
    programs = {
      nixfmt.enable = true;
      nixf-diagnose = {
        enable = true;
        ignore = [ "sema-primop-unknown" ];
      };
    };
  };
}
