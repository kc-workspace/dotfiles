#!/usr/bin/env bash

## Resolve the next calendar version: v<yyyy>.<m>.<n>
##   yyyy  year (UTC)
##   m     month, no leading zero (keeps it valid semver for the docker tags)
##   n     release counter within that month, from 0
## Reads the git tags of the current directory; writes version= and tag= to $GITHUB_OUTPUT.
## KDF_RESOLVE_DATE (YYYY-M, for tests) replaces the current date.

set -euo pipefail

main() {
  local prefix tags last version
  prefix="${KDF_RESOLVE_DATE:-$(date -u +%Y-%-m)}"
  prefix="${prefix/-/.}"
  echo "[info] version prefix: $prefix"
  echo "[info] total tags: $(git tag --list | wc -l | tr -d ' ')"

  tags="$(git tag --list "v${prefix}.*" | sed "s/^v${prefix}\.//" | { grep -E '^[0-9]+$' || true; } | sort -n)"
  echo "[info] tags in this month: $(tr '\n' ' ' <<<"${tags:-<none>}")"

  last="$(tail -n1 <<<"$tags")"
  version="${prefix}.$((${last:--1} + 1))"
  echo "[info] next version: $version (tag: v$version)"

  echo "version=$version" >>"$GITHUB_OUTPUT"
  echo "tag=v$version" >>"$GITHUB_OUTPUT"
}

main "$@"
