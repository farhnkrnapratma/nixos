#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2027 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

branch=$(git symbolic-ref --quiet --short HEAD || true)
if [ "$branch" != develop ]; then
  echo "update: switch to develop first (on ${branch:-a detached HEAD})" >&2
  exit 1
fi
if ! git diff --quiet HEAD -- flake.lock; then
  echo "update: flake.lock has uncommitted changes; commit or restore it first" >&2
  exit 1
fi

git pull --ff-only --quiet origin develop
nix flake update

if git diff --quiet -- flake.lock; then
  echo "update: flake.lock is already up to date"
  exit 0
fi

nix flake check

message="build(deps): update flake inputs"
printf '%s\n' "$message" | bunx --no-install commitlint
git commit --quiet -S -s -m "$message" -- flake.lock
git push --quiet origin develop
echo "update: pushed $(git rev-parse --short HEAD) to develop"
