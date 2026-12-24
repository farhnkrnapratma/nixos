<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Secrets

Secrets live in `secrets/secrets.yaml`, encrypted with
[sops](https://github.com/getsops/sops) and age. Only the encrypted file is
committed. Each host decrypts it at boot with
[sops-nix](https://github.com/Mic92/sops-nix), using its own SSH host key
converted to age, and writes each value to a file under `/run/secrets/`.

## Who can decrypt

`.sops.yaml` lists the age recipients:

| Key | Holder | Used for |
| --- | --- | --- |
| `fkp` | `~/.config/sops/age/keys.txt` on your machine | Editing the secrets |
| `server` | `/etc/ssh/ssh_host_ed25519_key` on the server | Decrypting at boot |
| `workstation` | Not added yet | — |

> [!IMPORTANT]
> Back up `~/.config/sops/age/keys.txt`. Without it (and without a host key
> that can decrypt), the secrets cannot be edited again.

## What's stored

| Path | Used by | Contents |
| --- | --- | --- |
| `fkp/password` | `modules/users/fkp.nix` | The account's password hash (`mkpasswd -m yescrypt`); decrypted before users are created (`/run/secrets-for-users/`) |
| `nix/access_tokens` | `modules/system/nix_github_token.nix` | One `nix.conf` line, `access-tokens = github.com=<token>`, using a fine-grained read-only GitHub token for public repos |
| `tailscale/authkey` | `modules/networking/tailscale.nix` | A Tailscale auth key that joins the server as `tag:server` |

## Editing

```sh
run secrets            # opens the decrypted file in $EDITOR; saving re-encrypts it
```

Then commit `secrets/secrets.yaml` and release it as usual. Never commit a
decrypted copy, and don't leave one on disk.

To add a value, add the key in the editor, then declare it in a module:

```nix
sops.secrets."service/api_key" = { };
# the path is config.sops.secrets."service/api_key".path
```

## Adding a host

A host needs its age recipient in `.sops.yaml` before its first switch.
Otherwise it can't decrypt the user's password hash.

1. On the new host, create the SSH host key once (sshd may not run yet):

   ```sh
   sudo ssh-keygen -t ed25519 -N "" -f /etc/ssh/ssh_host_ed25519_key
   ```

2. Print its age recipient:

   ```sh
   nix shell nixpkgs#ssh-to-age -c ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub
   ```

3. Add it to `.sops.yaml` under `keys` and in the `creation_rules` age list.
4. Re-encrypt for the new recipient list, on a machine that holds `keys.txt`:

   ```sh
   run secrets updatekeys
   ```

5. Commit `.sops.yaml` and `secrets/secrets.yaml`.

## Rotating a secret

- **GitHub token:** create a new fine-grained token (public repositories,
  read-only), put it in `nix/access_tokens` with `run secrets`, release, then
  revoke the old token on GitHub.
- **Tailscale auth key:** generate a new key for `tag:server` in the Tailscale
  admin console, update `tailscale/authkey`, release, then revoke the old key.
  A node that is already joined keeps working; the key is only used to join.
- **Password:** `mkpasswd -m yescrypt`, paste the hash into `fkp/password`, release.
