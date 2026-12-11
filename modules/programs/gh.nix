# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ env, ... }:
{
  flake.modules.homeManager.gh =
    { config, ... }:
    let
      user = env.users.${config.home.username};
      host = "github.com";
    in
    {
      programs.gh = {
        enable = true;
        gitCredentialHelper = {
          enable = true;
          hosts = [ "https://${host}" ];
        };
        settings = {
          editor = user.editor;
          git_protocol = "https";
          aliases = {
            ls = "repo ls";
            del = "repo delete";
            ref = "auth refresh -ch ${host}";
            sync = "repo sync";
            clone = "repo clone";
            login = "auth login -cwhp https -h ${host}";
            logout = "auth logout -u ${config.programs.gh.hosts.${host}.user} -h ${host}";
          };
        };
      };
    };
}
