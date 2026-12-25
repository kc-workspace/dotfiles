#!/usr/bin/env bash

## Only prompt when user passes --prompt (detected from .chezmoi.args)

# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "08 prompt only with --prompt"

write src/.chezmoi.yaml.tmpl <<'TMPL'
{{- $answer := dig "answer" "default" . -}}
{{- if has "--prompt" .chezmoi.args -}}
  {{- $answer = promptStringOnce . "answer" "Answer" $answer -}}
{{- end -}}
data:
  answer: {{ $answer | quote }}
TMPL

run init >/dev/null
check "no --prompt: default, no TTY needed, no --promptDefaults" "default" "$(config_value answer)"

run init --prompt --promptString "Answer=cli" >/dev/null
check "--prompt + --promptString: CLI answer" "cli" "$(config_value answer)"

run init >/dev/null
check "later init without --prompt keeps saved answer" "cli" "$(config_value answer)"

finish
