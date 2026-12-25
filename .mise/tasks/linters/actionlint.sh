#!/usr/bin/env bash
#MISE description="actionlint on .github/workflows (also shellcheck on every run:)"

## mise run linters:actionlint (.mise/lib/linters.sh)

set -euo pipefail

# shellcheck source=SCRIPTDIR/../../lib/linters.sh
source "$(dirname "$0")/../../lib/linters.sh"
linters_main actionlint
