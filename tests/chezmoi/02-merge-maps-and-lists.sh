#!/usr/bin/env bash

## How are maps and lists merged across layers?

# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "02 merge maps and lists"

write src/.chezmoidata/base.yaml <<'YAML'
list: [d1, d2]
map: { a: chezmoidata, b: chezmoidata, nested: { x: chezmoidata, y: chezmoidata } }
YAML
## one map split over two .chezmoidata files (read in name order)
write src/.chezmoidata/split-a.yaml <<'YAML'
split: { m: { a: first } }
## a dotted key stays one key in every data source
dotted: { a.b: chezmoidata }
YAML
write src/.chezmoidata/split-b.yaml <<'YAML'
split: { m: { b: second } }
YAML
write chezmoi.yaml <<'YAML'
data:
  dottedConfig: { a.b: config }
  list: [c1]
  map: { a: config, nested: { x: config } }
YAML
write override.yaml <<'YAML'
dottedOverride: { a.b: override }
list: [o1]
map: { b: override, nested: { y: override } }
YAML

check "config list replaces .chezmoidata list" '["c1"]' "$(render '{{ .list | toJson }}')"
check "config map merges deep with .chezmoidata map" \
  '{"a":"config","b":"chezmoidata","nested":{"x":"config","y":"chezmoidata"}}' \
  "$(render '{{ .map | toJson }}')"
check "override list replaces config list" '["o1"]' \
  "$(render '{{ .list | toJson }}' --override-data-file "$EXP_DIR/override.yaml")"
check "override map merges deep with lower layers" \
  '{"a":"config","b":"override","nested":{"x":"config","y":"override"}}' \
  "$(render '{{ .map | toJson }}' --override-data-file "$EXP_DIR/override.yaml")"
check ".chezmoidata files merge their maps deep" '{"m":{"a":"first","b":"second"}}' \
  "$(render '{{ .split | toJson }}')"
check "dotted keys stay unsplit (.chezmoidata, config data, --override-data-file)" \
  '{"a.b":"chezmoidata"} {"a.b":"config"} {"a.b":"override"}' \
  "$(render '{{ .dotted | toJson }} {{ .dottedConfig | toJson }} {{ .dottedOverride | toJson }}' --override-data-file "$EXP_DIR/override.yaml")"

finish
