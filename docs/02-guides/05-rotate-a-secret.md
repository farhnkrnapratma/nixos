<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Rotate a secret

Replace a secret with a new one and revoke the old one. Use this on a schedule, or at once when a secret may have leaked.

## Prerequisites

- The editing key, as in [Edit a secret](03-edit-a-secret.md).

## Steps

The order matters for every secret: put the new value in, release it, and only then revoke the old one, so no host is left without a working value.

### GitHub token (`nix/access_tokens`)

1. On GitHub, create a fine-grained token with read-only access to public repositories.
2. `run secrets`, and set the value to one `nix.conf` line: `access-tokens = github.com=<token>`.
3. Commit and release to `main`; the server upgrades from `main`.
4. Revoke the old token on GitHub.

### Tailscale auth key (`tailscale/authkey`)

1. In the Tailscale admin console, generate a new auth key for `tag:server`.
2. `run secrets`, and replace `tailscale/authkey`.
3. Commit and release.
4. Revoke the old key. A node that has already joined keeps working: the key is only used to join.

### User password (`fkp/password`)

1. Create a hash of the new password:

   ```sh
   nix shell nixpkgs#mkpasswd -c mkpasswd -m yescrypt
   ```

2. `run secrets`, and paste the hash into `fkp/password`.
3. Commit, release, and switch. The new password works after the switch.

## Troubleshooting

- **The server still uses the old value:** it upgrades from `main` once a day. Apply it now with [Update the server](07-update-the-server.md).

## See also

- [Secrets](../03-reference/04-secrets.md)

---

← [Give a host access to the secrets](04-give-a-host-access-to-secrets.md) · [Index](../README.md) · [Use the git server](06-use-the-git-server.md) →
