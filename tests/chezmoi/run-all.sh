#!/usr/bin/env bash

## Run every scenario; exit non-zero if any check fails.

set -uo pipefail
cd "$(dirname "$0")" || exit 1
failed=0
installed="$(chezmoi --version | sed -n 's/^chezmoi version v\([^,]*\).*/\1/p')"
echo "chezmoi installed: v$installed, pinned (.chezmoiversion): v$(cat ../../.chezmoiversion)"
echo
for script in [0-9]*.sh; do
  bash "$script" || failed=1
  echo
done
if [ "$failed" -eq 0 ]; then echo "all chezmoi behavior tests passed"; else echo "some chezmoi behavior tests FAILED (see tests/chezmoi/README.md)"; fi
exit "$failed"
