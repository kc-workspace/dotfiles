#!/usr/bin/env bash
#MISE description="markdownlint on the Markdown files (.github/linters/.markdownlint.yaml, .markdownlintignore)"

## mise run linters:markdownlint (.mise/lib/linters.sh)

set -euo pipefail

# shellcheck source=SCRIPTDIR/../../lib/linters.sh
source "$(dirname "$0")/../../lib/linters.sh"
linters_main markdownlint
