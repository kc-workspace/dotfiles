#!/usr/bin/env bash
#MISE description="yamllint on the YAML files (.github/linters/.yamllint.yml)"

## mise run linters:yamllint (.mise/lib/linters.sh)

set -euo pipefail

# shellcheck source=SCRIPTDIR/../../lib/linters.sh
source "$(dirname "$0")/../../lib/linters.sh"
linters_main yamllint
