<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Edit a secret

Change a value in `secrets/secrets.yaml`, or add a new one. Use this to change the password hash, a token or an auth key.

## Prerequisites

- The age key `~/.config/sops/age/keys.txt` (the `fkp` recipient in `.sops.yaml`). Without it, sops cannot decrypt the file.

## Steps

1. **Open the decrypted file.** `run secrets` runs `sops secrets/secrets.yaml`, which decrypts into a temporary file and opens `$EDITOR`. When you save and close, sops re-encrypts it for every recipient.

   ```sh
   run secrets
   ```

2. **Change or add the value.** Keys are nested YAML, for example:

   ```yaml
   service:
     api_key: the-new-value
   ```

3. **Declare a new key in a module** so sops-nix writes it to a file on the host. The file's path is `config.sops.secrets."<key>".path`, under `/run/secrets/`:

   ```nix
   sops.secrets."service/api_key" = { };
   ```

4. **Commit and release.** Commit only the encrypted `secrets/secrets.yaml`. The `pre-commit` hook refuses a copy that is not encrypted.

   ```sh
   git add secrets/secrets.yaml
   git commit -s -m "chore(secrets): rotate the service api key"
   ```

   A host picks up the new value at its next switch or auto-upgrade.

## Troubleshooting

- **`Failed to get the data key required to decrypt the SOPS file`:** your age key is not in `~/.config/sops/age/keys.txt`, or it is not a recipient in `.sops.yaml`.
- **A decrypted copy is left on disk:** delete it. Never commit one.

## See also

- [Secrets](../03-reference/04-secrets.md): what is stored and who can decrypt.
- [Rotate a secret](05-rotate-a-secret.md)

---

← [Add a host](02-add-a-host.md) · [Index](../README.md) · [Give a host access to the secrets](04-give-a-host-access-to-secrets.md) →
