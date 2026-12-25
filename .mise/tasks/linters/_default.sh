#!/usr/bin/env bash
#MISE description="Run every linter of the CI job lint (MegaLinter) with its config; fails when one fails"

## mise run linters [all|<name>...]: the linters of the CI job lint (.mise/lib/linters.sh)

set -euo pipefail

# shellcheck source=SCRIPTDIR/../../lib/linters.sh
source "$(dirname "$0")/../../lib/linters.sh"
linters_main "$@"
