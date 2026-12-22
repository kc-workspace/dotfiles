#!/usr/bin/env bash

## What can .chezmoi.yaml.tmpl see during `chezmoi init`?

# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "04 init template visibility"

write src/.chezmoidata/base.yaml <<<'fromChezmoidata: yes'
write override.yaml <<<'fromOverride: yes'
write src/.chezmoitemplates/helper <<<'{{- printf "got %s" . -}}'
write src/.chezmoi.yaml.tmpl <<'TMPL'
data:
  seesChezmoidata: {{ dig "fromChezmoidata" "no" . | quote }}
  seesOverride: {{ dig "fromOverride" "no" . | quote }}
  hasArgs: {{ gt (len .chezmoi.args) 0 }}
  hasSourceDir: {{ ne .chezmoi.sourceDir "" }}
  includesTemplate: {{ includeTemplate "helper" "arg" | quote }}
TMPL

run init --override-data-file "$EXP_DIR/override.yaml" >/dev/null
check ".chezmoidata is NOT visible in '.'" "no" "$(config_value seesChezmoidata)"
check "--override-data-file is NOT visible in '.'" "no" "$(config_value seesOverride)"
check ".chezmoi.args is available" "true" "$(config_value hasArgs)"
check ".chezmoi.sourceDir is available (source already cloned)" "true" "$(config_value hasSourceDir)"
check ".chezmoitemplates is available (includeTemplate)" "got arg" "$(config_value includesTemplate)"

finish
