#!/usr/bin/env bash
# editorconfig-checker with no arguments only sees files already tracked by
# git. Include untracked, non-ignored files so a local run matches CI.

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

mapfile -t files < <(git ls-files -co --exclude-standard)

if [[ ${#files[@]} -eq 0 ]]; then
  echo "No files to check."
  exit 0
fi

npx editorconfig-checker "${files[@]}"
