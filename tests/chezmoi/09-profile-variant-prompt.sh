#!/usr/bin/env bash

## Profile name (auto-detected) + variant (default depends on name), both overridable

# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "09 profile name + variant prompts"

## DETECTED stands in for the real detection (global/variables/profile)
write src/.chezmoi.yaml.tmpl <<'TMPL'
{{- $detected := env "DETECTED" | default "machine" -}}
{{- $name := promptChoiceOnce . (list "profile" "name") "profile.name" (list "machine" "docker") $detected -}}
{{- $defaultVariants := dict "machine" "full" "docker" "lite" -}}
{{- $variant := promptChoiceOnce . (list "profile" "variant") "profile.variant" (list "minimal" "lite" "full") (get $defaultVariants $name) -}}
data:
  profile:
    name: {{ $name | quote }}
    variant: {{ $variant | quote }}
TMPL
fresh() { rm -f "$EXP_CFG"; log ""; log "  (removed \$EXP_DIR/chezmoi.yaml: first init)"; }
profile() { render '{{ .profile.name }}/{{ .profile.variant }}' 2>/dev/null; }

fresh; run init --promptDefaults >/dev/null
check "nested path (list) saves profile.name / profile.variant" "machine/full" "$(profile)"

fresh; DETECTED=docker run init --promptDefaults >/dev/null
check "variant default follows detected name" "docker/lite" "$(profile)"

fresh; run init --promptDefaults --promptChoice "profile.variant=minimal" >/dev/null
check "--promptChoice (matched by prompt text) overrides variant" "machine/minimal" "$(profile)"

fresh; run init --promptDefaults --promptChoice "profile.name=docker" >/dev/null
check "override name: variant default follows overridden name" "docker/lite" "$(profile)"

fresh; run init --promptDefaults --promptString "profile.variant=minimal" >/dev/null
check "--promptString does NOT answer promptChoice*" "machine/full" "$(profile)"

run init --promptDefaults --promptChoice "profile.variant=lite" >/dev/null
check "cached: --promptChoice alone is ignored" "machine/full" "$(profile)"

run init --prompt --promptDefaults --promptChoice "profile.variant=lite" >/dev/null
check "cached: --prompt + --promptChoice replaces" "machine/lite" "$(profile)"

finish
