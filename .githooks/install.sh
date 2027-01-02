#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
#
# SPDX-License-Identifier: MIT OR Apache-2.0

set -euo pipefail

repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
hooks_dir=$(git rev-parse --path-format=absolute --git-path hooks)

for hook in pre-commit commit-msg; do
  src="$repo_root/.githooks/$hook"
  dest="$hooks_dir/$hook"
  [ -f "$src" ] || continue
  cp "$src" "$dest"
  chmod +x "$dest"
done
