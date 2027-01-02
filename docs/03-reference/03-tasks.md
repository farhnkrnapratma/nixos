<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Tasks

Shortcuts in `run.toml`, run with `run` from [easyutils](https://github.com/farhnkrnapratma/easyutils), which the flake installs. Each task is a plain command, so it also works without `run`.

## List them

```sh
run
```

Output:

```text
Targets:
  maintain            run fmt && run update && run check && run clean
  add                 git add -A
  secrets             nix shell nixpkgs#sops -c sops secrets/secrets.yaml
  secrets.updatekeys  nix shell nixpkgs#sops -c sops updatekeys secrets/secrets.yaml
  lint                nix shell nixpkgs#reuse -c reuse lint
  hooks               bash .githooks/install.sh
  clean               sudo nix-collect-garbage -d
  check               nix flake check
  fmt                 nix fmt
  push                git push
  rebuild             sudo nixos-rebuild switch --flake ".#$(hostname)"
  shell               nix develop
  update              bash scripts/update.sh
  graph               graphify update .
  release             bun scripts/release-gate.ts
  release.test        bun test scripts/
```

## All tasks

| Task | When to use it |
| --- | --- |
| `run check` | Before every commit: evaluates every host and runs the format check |
| `run fmt` | Format the Nix files (nixfmt, through treefmt) |
| `run update` | Update `flake.lock` (nixpkgs, home-manager, sops-nix, …). On `develop` only: when the lock changed and `nix flake check` passes, it commits `flake.lock` alone (signed, signed off, checked by commitlint) and pushes `develop` |
| `run rebuild` | Apply the configuration to the machine you are on |
| `run clean` | Free disk space; removes old generations |
| `run maintain` | `fmt`, `update`, `check`, `clean`, in that order |
| `run secrets` | Edit the secrets ([Edit a secret](../02-guides/03-edit-a-secret.md)) |
| `run secrets.updatekeys` | Re-encrypt after changing `.sops.yaml` |
| `run lint` | REUSE license check (also runs in CI) |
| `run hooks` | Install the `pre-commit` (TruffleHog) and `commit-msg` (commitlint) hooks |
| `run shell` | The dev shell: easyutils, reuse, sops, ssh-to-age, shfmt, shellcheck |
| `run add` | Stage everything |
| `run push` | Push the current branch |
| `run graph` | Refresh the code graph after editing modules |
| `run release vX.Y.Z` | Check a release tag before pushing it ([CONTRIBUTING](../../CONTRIBUTING.md#releasing)) |
| `run release.test` | Run the release gate's tests (also in CI) |

## See also

- [Add a program](../02-guides/01-add-a-program.md): a change that uses most of these.

---

← [env.nix](02-env-nix.md) · [Index](../README.md) · [Secrets](04-secrets.md) →
