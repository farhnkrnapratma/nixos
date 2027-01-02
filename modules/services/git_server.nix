# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

# Git over SSH (git@host:<repo>.git) with a read-only cgit web view on port 80.
# Each host decides which interfaces may reach port 80.
# New repositories: sudo -u git git init --bare /srv/git/<repo>.git
{ env, ... }:
{
  flake.modules.nixos.git_server =
    { pkgs, ... }:
    {
      users.groups.git = { };
      users.users.git = {
        isSystemUser = true;
        group = "git";
        home = "/srv/git";
        createHome = true;
        homeMode = "750";
        shell = "${pkgs.git}/bin/git-shell";
        openssh.authorizedKeys.keys = env.users.fkp.ssh_keys;
      };

      services.cgit.main = {
        enable = true;
        scanPath = "/srv/git";
        group = "git";
        # Web view only; cloning and pushing go over SSH.
        gitHttpBackend.enable = false;
        nginx.virtualHost = "git";
        settings = {
          root-title = "git";
          enable-git-config = true;
          remove-suffix = true;
          enable-http-clone = false;
        };
      };

      # Answer on any host name or address, not only "git".
      services.nginx.virtualHosts.git.default = true;

    };
}
