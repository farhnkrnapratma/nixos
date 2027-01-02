<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# How secrets work

How secrets get from the repository to a running host, and why the steps for a new host matter.

## Encrypted in git, decrypted on the host

Secrets live in `secrets/secrets.yaml`, encrypted with [sops](https://github.com/getsops/sops) and [age](https://age-encryption.org). Only the encrypted file is committed, so the repository can be public.

At boot, [sops-nix](https://github.com/Mic92/sops-nix) decrypts the file on the host and writes each value to its own file under `/run/secrets/` (a tmpfs, so nothing is written to disk). Values needed before users exist, such as the password hash, go to `/run/secrets-for-users/`.

## Who can decrypt

The file is encrypted for a list of recipients in `.sops.yaml`. A recipient is an age public key:

- **Your editing key** (`~/.config/sops/age/keys.txt`), so you can change the secrets.
- **Each host's SSH host key**, converted to age with `ssh-to-age`. A host already has this key, so no extra secret has to be copied to it.

Adding a recipient does not change existing copies: `sops updatekeys` re-encrypts the file for the new list, and that result has to be committed and deployed.

## Why the order matters for a new host

The user's password hash is a secret. If a host switches before it is a recipient, sops-nix cannot decrypt the hash and the account has no working password. That is why [Give a host access to the secrets](../02-guides/04-give-a-host-access-to-secrets.md) comes before the first switch.

## Limits

- Anyone with root on a host can read that host's decrypted secrets.
- Losing the editing key and every host key means the secrets can never be decrypted again. Back up `keys.txt`.

## See also

- [Secrets](../03-reference/04-secrets.md)

---

← [The dendritic layout](01-dendritic-layout.md) · [Index](../README.md) · [Server access](03-server-access.md) →
