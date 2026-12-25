#!/usr/bin/env bash

## Can init read --override-data-file from .chezmoi.args and save it into config?

# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "05 init persists override file via .chezmoi.args"

write override.yaml <<<'preset: full'
write src/.chezmoi.yaml.tmpl <<'TMPL'
{{- $args := .chezmoi.args -}}
{{- $path := "" -}}
{{- range $i, $a := $args -}}
  {{- if and (eq $a "--override-data-file") (lt (add $i 1) (len $args)) -}}
    {{- $path = index $args (add $i 1) -}}
  {{- else if hasPrefix "--override-data-file=" $a -}}
    {{- $path = trimPrefix "--override-data-file=" $a -}}
  {{- end -}}
{{- end -}}
{{- $override := dict -}}
{{- if $path -}}{{- $override = include $path | fromYaml -}}{{- end -}}
data:
  preset: {{ dig "preset" "lite" $override | quote }}
TMPL

run init >/dev/null
check "without file: default" "lite" "$(config_value preset)"
run init --override-data-file "$EXP_DIR/override.yaml" >/dev/null
check "'--override-data-file <path>': saved" "full" "$(config_value preset)"
run init "--override-data-file=$EXP_DIR/override.yaml" >/dev/null
check "'--override-data-file=<path>': saved" "full" "$(config_value preset)"
check "saved value used by later runs without flag" "full" "$(render '{{ .preset }}')"

finish
