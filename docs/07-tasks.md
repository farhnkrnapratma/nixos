<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Tasks

Common tasks live in `run.toml` and run with `run` from
[easyutils](https://github.com/farhnkrnapratma/easyutils), which the flake
installs. Run `run` with no arguments to list them. Each task is a plain
command, so it also works without `run`.

| Task | Command | When to use it |
| --- | --- | --- |
| `run check` | `nix flake check` | Before every commit: evaluates every host and check |
| `run fmt` | `nix fmt` | Format the Nix files |
| `run update` | `nix flake update` | Update `flake.lock` (nixpkgs, home-manager, sops-nix, …) |
| `run rebuild` | `sudo nixos-rebuild switch --flake ".#$(hostname)"` | Apply the configuration to the machine you are on |
| `run clean` | `sudo nix-collect-garbage -d` | Free disk space; removes old generations |
| `run maintain` | `fmt`, `update`, `check`, `clean` in order | Routine upkeep |
| `run secrets` | `sops secrets/secrets.yaml` | Edit the secrets ([Secrets](05-secrets.md)) |
| `run secrets updatekeys` | `sops updatekeys secrets/secrets.yaml` | Re-encrypt after changing `.sops.yaml` |
| `run lint` | `reuse lint` | Licence compliance (also runs in CI) |
| `run hooks` | `bash .githooks/install.sh` | Install the TruffleHog pre-commit hook |
| `run shell` | `nix develop` | The dev shell |
| `run add` | `git add -A` | Stage everything |
| `run push` | `git push` | Push the current branch |
| `run graph` | `graphify update .` | Refresh the code graph after editing modules |

## Typical change

```sh
git switch -c feature/my-change develop
# edit modules/...
run fmt && run check
sudo nixos-rebuild dry-build --flake .#workstation
git commit -s -m "feat(programs): add my-program"
```

Commit messages follow Conventional Commits; the `commit-msg` hook runs
commitlint.
