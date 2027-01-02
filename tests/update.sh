#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2027 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

# Drives scripts/update.sh against a throwaway repository, with stubs for nix, bunx and gpg.
set -euo pipefail

script=$(realpath "$(dirname "$0")/../scripts/update.sh")
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
export HOME=$root/home GIT_CONFIG_NOSYSTEM=1
mkdir -p "$HOME" "$root/bin"
git config --global user.name Tester
git config --global user.email tester@example.invalid
git config --global init.defaultBranch develop
git config --global gpg.program "$root/bin/gpg"

printf '#!%s\n' "$BASH" >"$root/bin/nix"
cat >>"$root/bin/nix" <<'STUB'
echo "$*" >>"$STUB_LOG"
case "$*" in
  "flake update") [ "${STUB_CHANGE:-1}" = 1 ] && echo "# updated" >>flake.lock ;;
  "flake check") exit "${STUB_CHECK:-0}" ;;
esac
exit 0
STUB
printf '#!%s\n' "$BASH" >"$root/bin/bunx"
cat >>"$root/bin/bunx" <<'STUB'
read -r header
echo "commitlint $header" >>"$STUB_LOG"
[[ $header =~ ^[a-z]+(\([a-z-]+\))?:\ [^A-Z].*[^.]$ ]]
STUB
printf '#!%s\n' "$BASH" >"$root/bin/gpg"
cat >>"$root/bin/gpg" <<'STUB'
cat >/dev/null
printf '\n[GNUPG:] SIG_CREATED D 22 8 00 1 TEST\n' >&2
printf -- '-----BEGIN PGP SIGNATURE-----\nstub\n-----END PGP SIGNATURE-----\n'
STUB
chmod +x "$root/bin/"*
export PATH=$root/bin:$PATH STUB_LOG=$root/log

fails=0
check() {
  if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails + 1)); fi
}

setup() {
  rm -rf "$root/remote.git" "$root/work" "$STUB_LOG"
  git init --quiet --bare "$root/remote.git"
  git init --quiet "$root/work"
  cd "$root/work"
  echo "{}" >flake.lock
  echo "notes" >README.md
  git add . && git commit --quiet -m "chore: start"
  git remote add origin "$root/remote.git"
  git push --quiet origin develop develop:main
  main_before=$(git --git-dir="$root/remote.git" rev-parse main)
  touch "$STUB_LOG"
}

run_update() {
  set +e
  bash "$script" >"$root/out" 2>&1
  rc=$?
  set -e
}

setup
echo "local edit" >>README.md
run_update
check "a changed lock exits 0" '[ "$rc" = 0 ]'
check "the commit reaches develop on the remote" '[ "$(git rev-parse HEAD)" = "$(git --git-dir="$root/remote.git" rev-parse develop)" ]'
check "the commit message passes commitlint" '[ "$(git log -1 --format=%s)" = "build(deps): update flake inputs" ]'
check "the commit is signed off" '[[ "$(git log -1 --format=%b)" == *"Signed-off-by: Tester <tester@example.invalid>"* ]]'
check "the commit is GPG-signed" '[[ "$(git cat-file -p HEAD)" == *"gpgsig -----BEGIN PGP SIGNATURE-----"* ]]'
check "only flake.lock is committed" '[ "$(git show --name-only --format= HEAD)" = flake.lock ]'
check "other local edits stay uncommitted" '[ "$(git status --porcelain)" = " M README.md" ]'
check "a successful update leaves main untouched" '[ "$(git --git-dir="$root/remote.git" rev-parse main)" = "$main_before" ]'
check "nix flake check runs before the commit" '[ "$(cat "$STUB_LOG")" = "$(printf "flake update\nflake check\ncommitlint build(deps): update flake inputs")" ]'

setup
STUB_CHANGE=0 run_update
check "an unchanged lock exits 0" '[ "$rc" = 0 ]'
check "an unchanged lock commits nothing" '[ "$(git rev-list --count HEAD)" = 1 ]'
check "an unchanged lock skips nix flake check" '[ "$(cat "$STUB_LOG")" = "flake update" ]'

setup
STUB_CHECK=1 run_update
check "a failing nix flake check fails the update" '[ "$rc" != 0 ]'
check "a failing nix flake check pushes nothing" '[ "$(git --git-dir="$root/remote.git" rev-list --count develop)" = 1 ]'

setup
git switch --quiet -c feature/x
run_update
check "another branch is refused" '[ "$rc" = 1 ] && [[ "$(cat "$root/out")" == *"switch to develop first"* ]]'
check "another branch runs nothing" '[ ! -s "$STUB_LOG" ]'

setup
git switch --quiet -c main
run_update
check "main is refused" '[ "$rc" = 1 ] && [[ "$(cat "$root/out")" == *"switch to develop first (on main)"* ]]'
check "main runs nothing" '[ ! -s "$STUB_LOG" ]'
check "a refused run on main leaves the remote main untouched" '[ "$(git --git-dir="$root/remote.git" rev-parse main)" = "$main_before" ]'

setup
echo "# mine" >>flake.lock
run_update
check "a locally edited flake.lock is refused" '[ "$rc" = 1 ] && [ ! -s "$STUB_LOG" ]'

[ "$fails" = 0 ] || { echo "$fails check(s) failed" >&2; exit 1; }
