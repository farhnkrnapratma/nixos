<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Troubleshooting

## `HTTP error 403 ... API rate limit exceeded` when fetching the flake

A `github:` flake URL goes through the GitHub REST API, which allows 60
unauthenticated requests an hour per IP. Shared egress (a VPN like Cloudflare
WARP, CI runners) runs out quickly.

- Use `git+https://github.com/<owner>/<repo>?ref=<branch>` instead of
  `github:<owner>/<repo>`. It uses git, not the API.
- On hosts that import `nix_github_token`, Nix authenticates GitHub requests
  with the token in `nix/access_tokens` (5,000 requests an hour).

## The server rebuilt the old configuration

Nix cached an earlier copy of `main`. Add `--refresh`:

```sh
sudo nixos-rebuild switch --refresh --flake "git+https://github.com/farhnkrnapratma/nixos?ref=main#server"
```

The auto-upgrade service already passes `--refresh`.

## `nix copy` fails: "lacks a signature by a trusted key"

The target only accepts store paths signed by a trusted key. Instead of copying
a local build, push a branch and build it on the target from git
(`?ref=<branch>`), or add a signing key on both sides.

## The host can't decrypt secrets at boot

Symptoms: no password works for `fkp`, Tailscale doesn't join, or sops-nix logs
"no key could decrypt".

- Check that `/etc/ssh/ssh_host_ed25519_key` exists on the host.
- Check that its age recipient is in `.sops.yaml` and that `run secrets updatekeys`
  was run and committed ([Secrets › Adding a host](05-secrets.md#adding-a-host)).
- Look for the decrypted files: `/run/secrets/` for normal secrets,
  `/run/secrets-for-users/` for `neededForUsers` ones such as the password hash.

## `git.fkp.my.id` doesn't resolve or connect

- The device must be on the tailnet: `tailscale status`.
- The VM must be running ([Server › The VM](06-server.md#the-vm)).
- MagicDNS names such as `server` may not resolve while Cloudflare WARP manages
  `/etc/resolv.conf`; the public `git.fkp.my.id` record works regardless.

## A command fails over SSH with a syntax error

The server's login shell is fish. Run bash syntax through bash:

```sh
ssh fkp@git.fkp.my.id bash -s <<'EOF'
for f in /srv/git/*.git; do echo "$f"; done
EOF
```
