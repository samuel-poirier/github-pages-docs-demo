#!/usr/bin/env bash
# Check internal links in a VitePress build as GitHub Pages will serve them.
#
# VitePress emits root-absolute URLs that start with /github-pages-docs-demo/.
# lychee resolves those only when the files sit under a matching directory and
# --root-dir is the parent of that directory. Keep the directory name in sync
# with `base` in docs/.vitepress/config.mts.
#
# Usage: scripts/check-links.sh [dist-dir]
# dist-dir defaults to docs/.vitepress/dist. CI passes the downloaded artifact.

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
dist="${1:-$repo_root/docs/.vitepress/dist}"
base_dir_name="github-pages-docs-demo"

if [[ "$dist" != /* ]]; then
  dist="$repo_root/$dist"
fi

if [[ ! -d "$dist" ]]; then
  echo "Built site not found at $dist" >&2
  echo "Run npm run build first." >&2
  exit 1
fi

if ! command -v lychee >/dev/null 2>&1; then
  echo "lychee is not on PATH. CI installs lycheeverse/lychee-action@v2 (lychee 0.24.2)." >&2
  exit 1
fi

stage="$repo_root/site-root"
rm -rf "$stage"
mkdir -p "$stage/$base_dir_name"
cp -a "$dist/." "$stage/$base_dir_name/"

lychee \
  --config "$repo_root/lychee.toml" \
  --root-dir "$stage" \
  --index-files index.html \
  --include-fragments=anchor-only \
  "$stage/$base_dir_name"
