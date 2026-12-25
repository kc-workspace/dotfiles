#!/usr/bin/env bash
#MISE description="shellcheck on the shell scripts"

## mise run linters:shellcheck (.mise/lib/linters.sh)

set -euo pipefail

# shellcheck source=SCRIPTDIR/../../lib/linters.sh
source "$(dirname "$0")/../../lib/linters.sh"
linters_main shellcheck
