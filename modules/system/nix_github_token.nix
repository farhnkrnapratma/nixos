# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  flake.modules.nixos.nix_github_token =
    { config, ... }:
    {
      # Authenticated GitHub fetches: 5000 requests an hour instead of 60 per IP.
      # The secret holds one nix.conf line: access-tokens = github.com=<token>.
      sops.secrets."nix/access_tokens" = { };
      nix.extraOptions = "!include ${config.sops.secrets."nix/access_tokens".path}";
    };
}
