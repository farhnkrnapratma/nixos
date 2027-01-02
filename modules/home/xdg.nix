# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ env, ... }:
{
  flake.modules.homeManager.xdg =
    { config, ... }:
    let
      user = env.users.${config.home.username};
    in
    {
      xdg = {
        enable = true;
        userDirs = {
          enable = true;
          desktop = null;
          music = null;
          publicShare = null;
          templates = null;
          videos = null;
          createDirectories = true;
          extraConfig = {
            XDG_PROJECTS_DIR = user.path.projects;
          };
        };
      };
    };
}
