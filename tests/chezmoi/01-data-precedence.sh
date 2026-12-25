#!/usr/bin/env bash

## Which data layer wins for the same key?
## .chezmoidata < config data: < --override-data-file < --override-data ?

# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "01 data precedence"

write src/.chezmoidata/base.yaml <<<'layer: chezmoidata'
write chezmoi.yaml <<<$'data:\n  layer: config'
write override.yaml <<<'layer: override-data-file'

check "config data beats .chezmoidata" "config" "$(render '{{ .layer }}')"
check "--override-data-file beats config data" "override-data-file" \
  "$(render '{{ .layer }}' --override-data-file "$EXP_DIR/override.yaml")"
check "--override-data beats config data" "override-data" \
  "$(render '{{ .layer }}' --override-data '{"layer":"override-data"}')"
check "both flags: --override-data beats --override-data-file" "override-data" \
  "$(render '{{ .layer }}' --override-data-file "$EXP_DIR/override.yaml" --override-data '{"layer":"override-data"}')"

finish
