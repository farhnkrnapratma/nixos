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
      # Prebuilt kernels from the overlay's Hydra, so the kernel is not compiled
      # locally. Apply once before switching kernels, so the cache is in use.
      nix.settings = {
        substituters = [ "https://cache.lantian.pub/lantian" ];
        trusted-public-keys = [ "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=" ];
      };
    };
}
