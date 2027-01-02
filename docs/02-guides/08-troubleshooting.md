<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Troubleshooting

Problems you are likely to hit with this flake, and how to fix them. Each heading is the symptom.

## `HTTP error 403 ... API rate limit exceeded` when fetching the flake

A `github:` flake URL goes through the GitHub REST API, which allows 60 unauthenticated requests an hour per IP. Shared egress (a VPN such as Cloudflare WARP, CI runners) runs out quickly.

- Use `git+https://github.com/<owner>/<repo>?ref=<branch>` instead of `github:<owner>/<repo>`. It uses git, not the API.
- Hosts that import `nix_github_token` authenticate with the token in `nix/access_tokens` (5,000 requests an hour).

## The server rebuilt the old configuration

Nix reused a cached copy of `main`. Add `--refresh`; see [Update the server](07-update-the-server.md).

## `nix copy` fails: "lacks a signature by a trusted key"

The target only accepts store paths signed by a trusted key. Push a branch and build it on the target from git (`?ref=<branch>`), or add a signing key on both sides.

## The host can't decrypt secrets at boot

Symptoms: no password works for `fkp`, Tailscale doesn't join, or sops-nix logs "no key could decrypt".

1. Check that `/etc/ssh/ssh_host_ed25519_key` exists on the host.
2. Check that its age recipient is in `.sops.yaml` and that `run secrets.updatekeys` was run and committed ([Give a host access to the secrets](04-give-a-host-access-to-secrets.md)).
3. Look for the decrypted files: `/run/secrets/` for normal secrets, `/run/secrets-for-users/` for the password hash.

## `git.fkp.my.id` doesn't resolve or connect

- The device must be on the tailnet: `tailscale status`.
- The VM must be running ([Server access › The VM](../04-explanation/03-server-access.md#the-vm)).
- MagicDNS names such as `server` may not resolve while Cloudflare WARP manages `/etc/resolv.conf`; the public `git.fkp.my.id` record works regardless.

## cgit shows "No repositories found" (HTTP 404)

`/srv/git` is empty. cgit answers `404` until the first repository exists; create one with [Use the git server](06-use-the-git-server.md).

## A command fails over SSH with a syntax error

The server's login shell is fish, so bash syntax passed straight to `ssh` fails:

```text
fish: Missing end to balance this for loop
```

Run it through bash instead:

```sh
ssh fkp@git.fkp.my.id bash -s <<'EOF'
for f in /etc/ssh/*.pub; do echo "$f"; done
EOF
```

Output:

```text
/etc/ssh/ssh_host_ed25519_key.pub
/etc/ssh/ssh_host_mldsa44_ed25519_key.pub
/etc/ssh/ssh_host_rsa_key.pub
```

## `run check` fails with a formatting diff

Run `run fmt`, then `run check` again.

## See also

- [Tasks](../03-reference/03-tasks.md)

---

← [Update the server](07-update-the-server.md) · [Index](../README.md) · [Hosts and profiles](../03-reference/01-hosts-and-profiles.md) →
