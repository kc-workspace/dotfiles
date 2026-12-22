#!/usr/bin/env bash
# shellcheck disable=SC2016 # template and zsh text in single quotes is meant literally
## Real data: every featureFlags entry of every layer (active or not) is valid, and every defined
## flag resolves (types, setting keys, requires) for every _dynamic.<platform>.<name>/<variant>.
# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "05 every flag resolves in every layer combination"

use_source
use_config "linux/alpine" "docker" "lite"

## "<platform> <name> <variant>" per line, from the data
combinations="$(cz execute-template '{{ range $platform, $layers := ._dynamic }}{{ range $key, $_ := $layers }}{{ if contains "/" $key }}{{ $platform }} {{ $key | replace "/" " " }}{{ "\n" }}{{ end }}{{ end }}{{ end }}')"
check "data has layer combinations" "yes" "$([ -n "$combinations" ] && echo yes || echo no)"

all='{{ $on := list }}{{ range $flag, $_ := ._definitions.featureFlags }}{{ $f := includeTemplate "cdata/featureFlags/helpers/get" (dict "context" $ "flag" $flag) | fromJson }}{{ if $f.enabled }}{{ $on = append $on $flag }}{{ end }}{{ end }}ok: {{ len ._definitions.featureFlags }} flags, enabled: {{ join " " $on }}'
while read -r platform name variant; do
  [ -n "$platform" ] || continue
  output="$(render "$all" --override-data "$(profile_override "$platform" "$name" "$variant")" 2>/dev/null)" || output="failed"
  check "$platform $name/$variant" "ok" "${output%%:*}"
  check "$platform $name/$variant: shell/zsh enabled" "yes" "$([[ " ${output#*enabled: } " == *" shell/zsh "* ]] && echo yes || echo no)"
done <<<"$combinations"

log ""
log "-- naming: a list setting has a plural key"
singular='{{ range $flag, $d := ._definitions.featureFlags }}{{ range $a, $x := (dig "default" "settings" dict $d) }}{{ if kindIs "slice" $x }}{{ if not (hasSuffix "s" $a) }}{{ $flag }} {{ $a }}{{ "\n" }}{{ end }}{{ else if kindIs "map" $x }}{{ range $b, $y := $x }}{{ if kindIs "slice" $y }}{{ if not (hasSuffix "s" $b) }}{{ $flag }} {{ $a }}.{{ $b }}{{ "\n" }}{{ end }}{{ else if kindIs "map" $y }}{{ range $c, $z := $y }}{{ if and (kindIs "slice" $z) (not (hasSuffix "s" $c)) }}{{ $flag }} {{ $a }}.{{ $b }}.{{ $c }}{{ "\n" }}{{ end }}{{ end }}{{ end }}{{ end }}{{ end }}{{ end }}{{ end }}'
check "every list setting key ends with s" "" "$(render "$singular")"

log ""
log '-- style: no flow map except {}; a flow list only when short (one line, at most 100 columns)'
flow="$(grep -rnE '(^|[:-])[[:space:]]+\{' "$EXP_SRC/.chezmoidata" | grep -vE '[[:space:]]\{\}[[:space:]]*(##.*)?$' || true)"
[ -z "$flow" ] || log "$flow"
check "no flow (JSON) map in .chezmoidata" "" "$flow"
## a list that is not closed on its line, or makes the line too long
long="$(grep -rnE '(^|[:-])[[:space:]]+\[' "$EXP_SRC/.chezmoidata" | grep -vE '^[^:]+:[0-9]+:.{0,100}$' || true)"
open="$(grep -rnE '(^|[:-])[[:space:]]+\[' "$EXP_SRC/.chezmoidata" | grep -vE '\][[:space:]]*(##.*)?$' || true)"
[ -z "$long$open" ] || log "$long$open"
check "flow lists in .chezmoidata are short" "" "$long$open"

log ""
log "-- every layer of every combination at once (cdata/featureFlags/helpers/validateAll)"
validate='{{ includeTemplate "cdata/featureFlags/helpers/validateAll" (dict "context" .) }}ok'
check "real data: every entry of every layer is valid" "ok" "$(render "$validate")"
check ".chezmoiignore calls validateAll in the marker-present branch" "1" \
  "$(sed -n '/{{- else }}/,$p' "$EXP_SRC/.chezmoiignore" | grep -c 'cdata/featureFlags/helpers/validateAll')"

## negative cases: the config is linux/alpine docker/lite, the bad entries are in other layers
write src/.chezmoidata/zz-test.yaml <<'YAML'
_base:
  featureFlags:
    shell/zhs: {value: true}
YAML
check_fails "typo name in _base" 'feature flag "shell/zhs" (_base.featureFlags.shell/zhs) is not defined' "$validate"
write src/.chezmoidata/zz-test.yaml <<'YAML'
_dynamic:
  darwin:
    machine/full:
      featureFlags:
        shell/zhs: {value: true}
YAML
check_fails "typo name in a layer that is not active" \
  'feature flag "shell/zhs" (_dynamic.darwin.machine/full.featureFlags.shell/zhs) is not defined' "$validate"
write src/.chezmoidata/zz-test.yaml <<'YAML'
_dynamic:
  linux/ubuntu:
    actions/lite:
      featureFlags:
        shell/zsh: {value: [1]}
YAML
check_fails "defined name, bad value in a layer that is not active" \
  'feature flag "shell/zsh" (_dynamic.linux/ubuntu.actions/lite.featureFlags.shell/zsh): value must be a boolean, an integer or a string, got list' "$validate"
write src/.chezmoidata/zz-test.yaml <<'YAML'
_dynamic:
  linux/debian:
    docker:
      featureFlags:
        shell/zsh: {settings: {keymap: {nested: vi}}}
YAML
check_fails "defined name, map for a scalar setting in a layer that is not active" \
  '(_dynamic.linux/debian.docker.featureFlags.shell/zsh): setting "keymap" must be' "$validate"
for name in 'shell::zsh' 'Shell/zsh' 'zsh' 'shell/zsh_x'; do
  write src/.chezmoidata/zz-test.yaml <<YAML
_definitions:
  featureFlags:
    "$name":
      default:
        value: false
YAML
  check_fails "flag name: $name" "feature flag \"$name\" (_definitions.featureFlags): the name must be <namespace>/<name>" "$validate"
done
write src/.chezmoidata/zz-test.yaml <<'YAML'
_definitions:
  featureFlags:
    shell/zsh/extra:
      default:
        value: false
YAML
check_fails "flag name: directory of another flag" 'feature flag "shell/zsh" (_definitions.featureFlags) is also the directory of flag "shell/zsh/extra"' "$validate"
rm "$EXP_SRC/.chezmoidata/zz-test.yaml"
check_fails "typo name in _overrides (--override-data)" 'feature flag "shell/zhs" (_overrides.featureFlags.shell/zhs) is not defined' \
  "$validate" --override-data "$(flag_override shell/zhs '{"value":true}')"
check "valid again without the bad entries" "ok" "$(render "$validate")"

log ""
log "-- comments: installed files use ## lines, {{/* */}} only in .chezmoitemplates/"
## template_comments <dir> - files under <dir> (outside .chezmoitemplates/ and the .chezmoi*
## special files, which chezmoi does not install) that have a {{/* */}} comment
template_comments() {
  (cd "$1" && grep -rlE '\{\{-? */\*' . --exclude='.chezmoi*' --exclude-dir=.chezmoitemplates | LC_ALL=C sort | tr '\n' ' ')
}
check "no template comment in a managed target or flag content" "" "$(template_comments "$REPO/home")"
write src/.featureFlags/shell/zsh/probe.tmpl <<<'{{- /* probe */ -}}'
write src/dot_probe.tmpl <<<'x {{/* probe */}}'
check "the check finds one (probes)" "./.featureFlags/shell/zsh/probe.tmpl ./dot_probe.tmpl " "$(template_comments "$EXP_SRC")"
rm "$EXP_SRC/.featureFlags/shell/zsh/probe.tmpl" "$EXP_SRC/dot_probe.tmpl"
if [ -e "$MARKER" ]; then
  log ""
  log "-- a normal chezmoi command fails on a typo name ($MARKER exists)"
  run init --promptDefaults >/dev/null
  check "managed works with valid data" ".zshrc" "$(run managed | grep -x '.zshrc')"
  write src/.chezmoidata/zz-test.yaml <<'YAML'
_dynamic:
  darwin:
    machine/full:
      featureFlags:
        shell/zhs: {value: true}
YAML
  for command in managed status diff "apply --force"; do
    status=0
    # shellcheck disable=SC2086 # split on purpose
    output="$(run $command 2>&1)" || status=$?
    check "$command fails naming the flag and the layer" "yes" \
      "$([ "$status" -ne 0 ] && [[ "$output" == *'"shell/zhs" (_dynamic.darwin.machine/full.featureFlags.shell/zhs) is not defined'* ]] && echo yes || echo no)"
  done
  check "apply wrote nothing" "no" "$([ -e "$EXP_DIR/dst/.zshrc" ] && echo yes || echo no)"
else
  log "-- chezmoi commands on a typo name: skipped, $MARKER is missing (run this in the sandbox)"
fi

finish
