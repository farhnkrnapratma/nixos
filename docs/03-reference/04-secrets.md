<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Secrets

What `secrets/secrets.yaml` stores and who can decrypt it. For the editing steps, see [Edit a secret](../02-guides/03-edit-a-secret.md).

## Recipients (`.sops.yaml`)

| Key | Holder | Used for |
| --- | --- | --- |
| `fkp` | `~/.config/sops/age/keys.txt` on the owner's machine | Editing |
| `server` | `/etc/ssh/ssh_host_ed25519_key` on the server, as age | Decrypting at boot |
| `workstation` | Not added yet | — |

> [!IMPORTANT]
> Back up `~/.config/sops/age/keys.txt`. Without it, and without a host key that can decrypt, the secrets cannot be edited again.

## Stored values

| Key | Used by | Contents | Decrypted to |
| --- | --- | --- | --- |
| `fkp/password` | `modules/users/fkp.nix` | The account's password hash (`mkpasswd -m yescrypt`) | `/run/secrets-for-users/` (before users are created) |
| `nix/access_tokens` | `modules/system/nix_github_token.nix` | One `nix.conf` line: `access-tokens = github.com=<token>` (fine-grained, read-only, public repos) | `/run/secrets/` |
| `tailscale/authkey` | `modules/networking/tailscale.nix` | An auth key that joins the server as `tag:server` | `/run/secrets/` |

## See also

- [How secrets work](../04-explanation/02-how-secrets-work.md)
- [Rotate a secret](../02-guides/05-rotate-a-secret.md)

---

← [Tasks](03-tasks.md) · [Index](../README.md) · [Modules](05-modules.md) →
