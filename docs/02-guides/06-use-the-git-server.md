<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Use the git server

Create, push and clone repositories on the private git server that the `server` host runs. Use this when you want a copy of a project off GitHub.

## Prerequisites

- Your device is on the same tailnet as the server (`tailscale status` lists `server`).
- The VM is running (see [Server access](../04-explanation/03-server-access.md#the-vm)).
- Your SSH key is in `env.users.fkp.ssh_keys`.

## Steps

1. **Check the connection.** `git.fkp.my.id` points at the server's tailnet address, so it only works from tailnet devices:

   ```sh
   ssh fkp@git.fkp.my.id hostname
   ```

   Output:

   ```text
   server
   ```

2. **Create a bare repository.** Repositories live in `/srv/git`, owned by the `git` user:

   ```sh
   ssh fkp@git.fkp.my.id 'sudo -u git git init --bare -b main /srv/git/project.git'
   ```

   Output:

   ```text
   Initialized empty Git repository in /srv/git/project.git/
   ```

3. **Push an existing project** over SSH as the `git` user, whose shell is `git-shell`:

   ```sh
   git remote add origin git@git.fkp.my.id:project.git
   git push -u origin --all
   git push origin --tags
   ```

   Output (for a project with a `main` branch and a `v0` tag):

   ```text
   To git.fkp.my.id:project.git
    * [new branch]      main -> main
   branch 'main' set up to track 'origin/main'.
   To git.fkp.my.id:project.git
    * [new tag]         v0 -> v0
   ```

4. **Clone it elsewhere:**

   ```sh
   git clone git@git.fkp.my.id:project.git
   ```

   Output:

   ```text
   Cloning into 'project'...
   ```

5. **Set what cgit shows** (optional). cgit, a read-only web view, is at `http://git.fkp.my.id/` on the tailnet:

   ```sh
   ssh fkp@git.fkp.my.id 'sudo -u git git -C /srv/git/project.git config gitweb.description "Short description"'
   ssh fkp@git.fkp.my.id 'sudo -u git git -C /srv/git/project.git config gitweb.owner "fkp"'
   ```

   The index page then lists the repository as `project  Short description  fkp`.

## Troubleshooting

- **`ssh: Could not resolve hostname git.fkp.my.id`** or a timeout: the device is not on the tailnet, or the VM is off.
- **`fish: Missing end to balance this for loop`** (or another fish error): the server's login shell is fish. Wrap bash syntax in `bash -s`; see [Troubleshooting](08-troubleshooting.md#a-command-fails-over-ssh-with-a-syntax-error).
- **`git clone http://git.fkp.my.id/project` fails** with `fatal: repository 'http://git.fkp.my.id/project/' not found`: cgit does not serve clones. Clone over SSH.
- **cgit answers `404` with "No repositories found":** `/srv/git` is empty. Create a repository (step 2).
- **`ls /srv/git` is refused, or a glob over it prints the pattern itself:** `/srv/git` belongs to `git:git` with mode `750`, and `fkp` is not in the `git` group. Run such commands as `sudo -u git …`.

## See also

- [Server access](../04-explanation/03-server-access.md)

---

← [Rotate a secret](05-rotate-a-secret.md) · [Index](../README.md) · [Update the server](07-update-the-server.md) →
