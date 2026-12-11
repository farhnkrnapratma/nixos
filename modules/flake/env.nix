# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ lib, ... }:
let
  env = fromTOML (builtins.readFile ../../secrets/env.toml);
in
{
  _module.args.env = env;
  systems = lib.unique (lib.mapAttrsToList (_: host: host.system) env.hosts);
}
