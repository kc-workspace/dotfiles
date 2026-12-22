#!/usr/bin/env bash

## Does --override-data-file stick after the run that used it?

# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "03 override is not persisted"

write chezmoi.yaml <<<$'data:\n  layer: config'
write override.yaml <<<'layer: override-data-file'

check "with flag" "override-data-file" \
  "$(render '{{ .layer }}' --override-data-file "$EXP_DIR/override.yaml")"
check "next run without flag falls back to config data" "config" "$(render '{{ .layer }}')"

finish
