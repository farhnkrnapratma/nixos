# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ inputs, ... }:
{
  flake.modules.nixos.kernel_cachyos =
    { pkgs, ... }:
    {
      nixpkgs.overlays = [ inputs.cachyos-kernel.overlays.default ];
      boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore;
    };
}
