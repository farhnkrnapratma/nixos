<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Give a host access to the secrets

Add a host's key to the recipients of `secrets/secrets.yaml`. Do this once per host, before its first switch; otherwise the host cannot decrypt the user's password hash and nobody can log in.

## Prerequisites

- Shell access to the new host.
- A machine with the editing key `~/.config/sops/age/keys.txt`.

## Steps

1. **Create the SSH host key** on the new host, if `/etc/ssh/ssh_host_ed25519_key` does not exist yet. sshd may not be running, so it might not have created one:

   ```sh
   sudo ssh-keygen -t ed25519 -N "" -f /etc/ssh/ssh_host_ed25519_key
   ```

2. **Convert its public key to an age recipient.** sops-nix decrypts with the host key converted to age, so the recipient is derived from the public key:

   ```sh
   nix shell nixpkgs#ssh-to-age -c ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub
   ```

   Output (from a throwaway demo key; yours differs):

   ```text
   age1pt7zcu44z54u6q7hk4aqkc2nwd20zchzcusxrhwyhxkr6vgxw4cssepmah
   ```

3. **Add the recipient to `.sops.yaml`**, under `keys` and in the `creation_rules` age list:

   ```yaml
   keys:
     - &fkp age1wr7kdmpum2vz7qupcwf0h4rhrsudmrnsu2lmjj9lmfj00zfysu5qj47eal
     - &server age1pvkuws5t8wepnykwf0glnj025kfvm8kcjxguwfnuspwcj4t359zq0zvj2n
     - &laptop2 age1pt7zcu44z54u6q7hk4aqkc2nwd20zchzcusxrhwyhxkr6vgxw4cssepmah
   creation_rules:
     - path_regex: ^secrets/secrets\.yaml$
       key_groups:
         - age:
             - *fkp
             - *server
             - *laptop2
   ```

4. **Re-encrypt for the new recipient list**, on the machine with the editing key:

   ```sh
   run secrets.updatekeys
   ```

   sops shows the added recipient and asks for confirmation.

5. **Commit both files:**

   ```sh
   git add .sops.yaml secrets/secrets.yaml
   git commit -s -m "chore(secrets): add laptop2 as a recipient"
   ```

## Troubleshooting

- **After the switch, sops-nix logs "no key could decrypt":** the key in `.sops.yaml` is not this host's, or `updatekeys` was not committed. Compare step 2's output with `.sops.yaml`.

## See also

- [How secrets work](../04-explanation/02-how-secrets-work.md)

---

← [Edit a secret](03-edit-a-secret.md) · [Index](../README.md) · [Rotate a secret](05-rotate-a-secret.md) →
