#!/usr/bin/env bash

## Run every test on the real source; exit non-zero if any check fails.
## On the host the marker is missing, so the apply path is skipped (it runs in the sandbox:
## `bash ~/.local/share/chezmoi/tests/source/run-all.sh`). CI runs this twice: before and after
## the job creates the marker.

set -uo pipefail
cd "$(dirname "$0")" || exit 1
failed=0
for script in [0-9]*.sh; do
  bash "$script" || failed=1
  echo
done
if [ "$failed" -eq 0 ]; then echo "all source tests passed"; else echo "some source tests FAILED"; fi
exit "$failed"
