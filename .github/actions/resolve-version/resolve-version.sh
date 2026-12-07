#!/usr/bin/env bash
## Resolve next calendar version: v<yyyy>.<m>.<n>
##   yyyy = year, m = month (no leading zero, keep it valid semver for docker tags)
##   n    = release counter within that month, starting from 0
## Require git tags to be fetched (actions/checkout with fetch-depth: 0 and fetch-tags: true)

set -euo pipefail

main() {
  local prefix tags last version
  prefix="$(date -u +%Y).$(date -u +%-m)"
  echo "[info] current date (UTC): $(date -u +%Y-%m-%d), version prefix: $prefix"
  echo "[info] total tags: $(git tag --list | wc -l | tr -d ' '), latest tag: $(git describe --tags --abbrev=0 2>/dev/null || echo '<none>')"

  tags="$(git tag --list "v${prefix}.*" | sed "s/^v${prefix}\.//" | { grep -E '^[0-9]+$' || true; } | sort -n)"
  echo "[info] tags in this month: $(tr '\n' ' ' <<<"${tags:-<none>}")"

  last="$(tail -n1 <<<"$tags")"
  version="${prefix}.$((${last:--1} + 1))"
  echo "[info] next version: $version (tag: v$version)"

  echo "version=$version" >>"$GITHUB_OUTPUT"
  echo "tag=v$version" >>"$GITHUB_OUTPUT"
}

main "$@"
