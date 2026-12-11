# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ env, ... }:
{
  flake.modules.homeManager.git =
    {
      lib,
      config,
      ...
    }:
    let
      user = env.users.${config.home.username};
    in
    {
      programs.git = {
        enable = true;
        attributes = [
          "* text=auto eol=lf"
          "*.lock linguist-generated=true"
          "*.lock merge=ours"
        ];
        ignores = [
          "*~"
          "*.ignore.*"
        ];
        maintenance = {
          enable = true;
          repositories = [
            "${user.path.projects}/cache"
            "${user.path.flake}"
          ];
          timers = {
            daily = "daily";
            hourly = "hourly";
            weekly = "weekly";
          };
        };
        settings = {
          core = {
            editor = user.editor;
            whitespace = "trailing-space,space-before-tab";
          };
          init.defaultBranch = "main";
        };
        signing = lib.mkIf config.programs.gpg.enable {
          format = "openpgp";
          signByDefault = true;
          signer = "${config.home.profileDirectory}/bin/gpg";
        };
      };
    };
}
