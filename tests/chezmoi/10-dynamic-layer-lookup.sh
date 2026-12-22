#!/usr/bin/env bash

## Lookup _dynamic.<platform>.<name> then _dynamic.<platform>.<name>/<variant> (keys contain `/`)

# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "10 _dynamic.<platform>.<name>[/<variant>] lookup"

write src/.chezmoidata/dynamic.yaml <<'YAML'
_dynamic:
  linux/debian:
    machine:
      featureFlags: [a, b]
    machine/full:
      featureFlags: [b, c]
YAML

## concat name layer + variant layer, drop duplicates; fail if variant layer missing
write src/.chezmoitemplates/flags <<'TMPL'
{{- $platform := index . 0 -}}{{- $name := index . 1 -}}{{- $variant := index . 2 -}}{{- $data := index . 3 -}}
{{- $layers := dig "_dynamic" $platform dict $data -}}
{{- $full := printf "%s/%s" $name $variant -}}
{{- if not (hasKey $layers $full) -}}
  {{- fail (printf "no _dynamic.%s.%s" $platform $full) -}}
{{- end -}}
{{- concat (dig $name "featureFlags" list $layers) (dig $full "featureFlags" list $layers) | uniq | join "," -}}
TMPL

check "dig handles / in platform and variant keys" "a,b,c" \
  "$(render '{{ template "flags" (list "linux/debian" "machine" "full" .) }}')"

if render '{{ template "flags" (list "linux/debian" "machine" "lite" .) }}' >/dev/null; then status=ok; else status=error; fi
check "missing variant layer fails" "error" "$status"

finish
