#!/usr/bin/env bash

## Feature flag helpers (home/.chezmoitemplates/cdata/featureFlags): resolution per layer, value
## and settings types, the enabled rule and every validation failure.
## Uses fixture flags (test/*) added to a temp copy of home/, so real data can change freely.

# shellcheck disable=SC2016 # template and zsh text in single quotes is meant literally
# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "02 feature flag helpers"

use_source
use_config "test/os" "machine" "full"
write src/.chezmoidata/zz-test.yaml <<'YAML'
_definitions:
  featureFlags:
    test/plain:
      description: set by no layer
      default:
        value: false
        settings: {from: default, count: 1, items: [a, b], on: false}
    test/layers:
      description: set by every layer
      default:
        value: false
        settings: {from: default, keep: default, count: 1, items: [a, b]}
    test/int: {default: {value: 2}}
    test/zero: {default: {value: 0}}
    test/float: {default: {value: 2.0}}
    test/needs:
      requires: ['test/plain']
      default: {value: true}
    test/needs-chain:
      requires: ['test/needs']
      default: {value: true}
    test/needs-off:
      requires: ['test/plain']
      default: {value: false}
    test/loop-a:
      requires: ['test/loop-b']
      default: {value: true}
    test/loop-b:
      requires: ['test/loop-a']
      default: {value: true}
    test/bad-definition:
      default:
        value: false
        settings: {l1: {l2: {l3: {x: 1}}}}
    test/nested:
      description: nested settings
      default:
        value: true
        settings:
          flat: 1
          group:
            a: default
            keep: default
            inner: {b: default, items: [x, y]}
    test/no-value:
      default: {settings: {}}
_base:
  featureFlags:
    test/layers: {value: base, settings: {from: base}}
    test/nested: {settings: {group: {a: base, inner: {items: [z]}}}}
_dynamic:
  test/os:
    machine:
      featureFlags:
        test/layers: {settings: {from: name, items: [c]}}
    machine/lite: {}
    machine/full:
      featureFlags:
        test/layers: {settings: {from: variant, count: 2}}
    machine/bad:
      featureFlags:
        test/plain: {settings: {from: {nested: 1}}}
    docker/lite: {}
YAML

helpers="cdata/featureFlags/helpers"
## call <helper> <flag> [extra dict pairs] - template expression calling one helper (no braces)
call() {
  printf 'includeTemplate "%s/%s" (dict "context" . "flag" "%s" %s)' "$helpers" "$1" "$2" "${3:-}"
}
variant() {
  overrides "{\"settings\":{\"profile\":{\"name\":\"$1\",\"variant\":\"$2\"}}}"
}

log ""
log "-- resolution: later layer wins"
check "no layer: definition default" "default" \
  "$(render "{{ $(call setting test/plain '"key" "from"') | fromJson }}")"
check "_base beats the default" "base" \
  "$(render "{{ $(call setting test/layers '"key" "from"') | fromJson }}" --override-data "$(variant docker lite)")"
check "_dynamic.<platform>.<name> beats _base" "name" \
  "$(render "{{ $(call setting test/layers '"key" "from"') | fromJson }}" --override-data "$(variant machine lite)")"
check "_dynamic.<platform>.<name>/<variant> beats <name>" "variant" \
  "$(render "{{ $(call setting test/layers '"key" "from"') | fromJson }}")"
check "_overrides beats every layer (--override-data)" "override" \
  "$(render "{{ $(call setting test/layers '"key" "from"') | fromJson }}" \
    --override-data "$(flag_override test/layers '{"settings":{"from":"override"}}')")"
check "settings merge per key, a list is replaced, value kept from _base" \
  '{"description":"set by every layer","enabled":true,"name":"test/layers","requires":[],"settings":{"count":2,"from":"variant","items":["c"],"keep":"default"},"value":"base"}' \
  "$(render "{{ $(call get test/layers) }}")"
check "_overrides replaces a list" '["x","y"]' \
  "$(render "{{ $(call setting test/layers '"key" "items"') }}" \
    --override-data "$(flag_override test/layers '{"settings":{"items":["x","y"]}}')")"
check "get returns an object" "variant 2 true" \
  "$(render "{{ \$f := $(call get test/layers) | fromJson }}{{ \$f.settings.from }} {{ \$f.settings.count }} {{ \$f.enabled }}")"

log ""
log "-- enabled rule: disabled when value is false, 0 or \"\""
enabled() {
  render "{{ $(call isEnabled test/plain) }}" --override-data "$(flag_override test/plain "{\"value\":$1}")"
}
check "value false" "false" "$(enabled 'false')"
check "value 0" "false" "$(enabled '0')"
check 'value ""' "false" "$(enabled '""')"
check 'value "false" (a string)' "true" "$(enabled '"false"')"
check 'value "0" (a string)' "true" "$(enabled '"0"')"
check "value -1" "true" "$(enabled '-1')"
check "value true" "true" "$(enabled 'true')"
check "value 1" "true" "$(enabled '1')"
check 'value "x"' "true" "$(enabled '"x"')"
check "value 0 written in YAML" "false" "$(render "{{ $(call isEnabled test/zero) }}")"
check "value 2 written in YAML" "true" "$(render "{{ $(call isEnabled test/int) }}")"
check "isEnabled | fromJson is a boolean" "bool off" \
  "$(render "{{ \$on := $(call isEnabled test/plain) | fromJson }}{{ kindOf \$on }} {{ if \$on }}on{{ else }}off{{ end }}")"

log ""
log "-- types: boolean, integer, string; a list stays a list"
## kind <helper> <flag> [extra] [chezmoi args...] - "<value> <go kind>" after fromJson
kind() {
  local helper="$1" flag="$2" extra="${3:-}"
  shift 2
  [ "$#" -gt 0 ] && shift
  render "{{ \$v := $(call "$helper" "$flag" "$extra") | fromJson }}{{ \$v }} {{ kindOf \$v }}" "$@"
}
check "value: boolean" "false bool" "$(kind value test/plain)"
check "value: string" "base string" "$(kind value test/layers)"
check "value: integer from YAML (2, not 2.0)" "2 int64" "$(kind value test/int)"
check "value: integer helper output is 2" "2" "$(render "{{ $(call value test/int) }}")"
check "value: 2.0 in YAML is the integer 2" "2 int64" "$(kind value test/float)"
check "value: integer from --override-data (JSON)" "7 int64" \
  "$(kind value test/plain "" --override-data "$(flag_override test/plain '{"value":7}')")"
check "setting: integer from YAML" "2 int64" "$(kind setting test/layers '"key" "count"')"
check "setting: large integer is not 1e+06" "1000000 int64" \
  "$(kind setting test/plain '"key" "count"' --override-data "$(flag_override test/plain '{"settings":{"count":1000000}}')")"
check "setting: boolean" "false bool" "$(kind setting test/plain '"key" "on"')"
check "setting: string" "default string" "$(kind setting test/plain '"key" "from"')"
check "setting: list" "[a b] slice" "$(kind setting test/plain '"key" "items"')"
check "setting: list items can be ranged" "a,b," \
  "$(render "{{ range $(call setting test/plain '"key" "items"') | fromJson }}{{ . }},{{ end }}")"
check "setting: list of mixed scalars" '[1,"a",true]' \
  "$(render "{{ $(call setting test/plain '"key" "items"') }}" --override-data "$(flag_override test/plain '{"settings":{"items":[1,"a",true]}}')")"
check "setting: type check passes" "1" "$(render "{{ $(call setting test/plain '"key" "count" "type" "integer"') }}")"

log ""
log "-- validation: the render fails and names the flag, the layer and the allowed forms"
bad() {
  local name="$1" expected="$2" json="$3"
  check_fails "$name" "$expected" "{{ $(call get test/plain) }}" --override-data "$(flag_override test/plain "$json")"
}
check_fails "flag not in _definitions" 'feature flag "test/nope" is not defined' "{{ $(call isEnabled test/nope) }}"
check_fails "flag set in a layer but not in _definitions" 'feature flag "test/nope" is not defined' \
  "{{ $(call get test/nope) }}" --override-data "$(flag_override test/nope '{"value":true}')"
bad "value: list" 'feature flag "test/plain" (_overrides.featureFlags.test/plain): value must be a boolean, an integer or a string, got list' '{"value":[1]}'
bad "value: map" 'value must be a boolean, an integer or a string, got map' '{"value":{"a":1}}'
bad "value: null" 'value must be a boolean, an integer or a string, got null' '{"value":null}'
bad "value: non-integer number" 'value must be a boolean, an integer or a string, got non-integer number: 2.5' '{"value":2.5}'
bad "setting: map where the definition has none" 'setting "from" must be a boolean, an integer, a string or a list of them (it is not a map in the definition), got map' '{"settings":{"from":{"a":1}}}'
bad "setting: list with a map" 'setting "items" must be a boolean, an integer, a string or a list of them, got a list with map at index 1' '{"settings":{"items":["a",{"b":1}]}}'
bad "setting: list with a list" 'got a list with list at index 0' '{"settings":{"items":[["a"]]}}'
bad "setting: non-integer number" 'setting "count" must be a boolean, an integer, a string or a list of them, got non-integer number' '{"settings":{"count":1.5}}'
bad "setting: key not in the definition" 'setting "nope" is not defined in _definitions.featureFlags.test/plain.default.settings (defined: count, from, items, on)' '{"settings":{"nope":1}}'
bad "setting: key with a dot" 'setting "a.b": a key cannot contain a dot' '{"settings":{"a.b":1}}'
nested() { check_fails "$1" "$2" "{{ $(call get test/nested) }}" --override-data "$(flag_override test/nested "$3")"; }
check "nested: maps merge per key at every level, a list is replaced" \
  '{"flat":1,"group":{"a":"base","inner":{"b":"override","items":["z"]},"keep":"default"}}' \
  "$(render "{{ ($(call get test/nested) | fromJson).settings | toJson }}" --override-data "$(flag_override test/nested '{"settings":{"group":{"inner":{"b":"override"}}}}')")"
check "nested: setting helper takes a dotted key" 'base ["z"] 1' \
  "$(render "{{ $(call setting test/nested '"key" "group.a" "type" "string"') | fromJson }} {{ $(call setting test/nested '"key" "group.inner.items" "type" "list"') }} {{ $(call setting test/nested '"key" "flat"') }}")"
check "nested: setting helper returns a map" '{"b":"default","items":["z"]}' \
  "$(render "{{ $(call setting test/nested '"key" "group.inner" "type" "map"') }}")"
check_fails "nested: setting helper, unknown nested key" 'feature flag "test/nested" has no setting "group.nope"' \
  "{{ $(call setting test/nested '"key" "group.nope"') }}"
nested "nested: key not in the definition" 'setting "group.nope" is not defined in _definitions.featureFlags.test/nested.default.settings (defined: group.a, group.inner, group.keep)' '{"settings":{"group":{"nope":1}}}'
nested "nested: key not in the definition (level 2)" 'setting "group.inner.c" is not defined' '{"settings":{"group":{"inner":{"c":1}}}}'
nested "nested: scalar where the definition has a map" 'setting "group" must be a map (it is a map in the definition; keys: a, inner, keep), got boolean: false' '{"settings":{"group":false}}'
nested "nested: map where the definition has a scalar" 'setting "group.a" must be a boolean, an integer, a string or a list of them (it is not a map in the definition), got map' '{"settings":{"group":{"a":{"x":1}}}}'
nested "nested: third level map" 'setting "group.inner.b" is a map nested too deep' '{"settings":{"group":{"inner":{"b":{"x":1}}}}}'
nested "nested: list with a map" 'setting "group.inner.items" must be a boolean, an integer, a string or a list of them, got a list with map at index 0' '{"settings":{"group":{"inner":{"items":[{"a":1}]}}}}'
bad "settings: not a map" 'settings must be a map' '{"settings":[1]}'
bad "entry: unknown key" 'unknown key "valeu" (allowed: value, settings)' '{"valeu":true}'
check_fails "entry: not a map" 'must be a map { value, settings }, got boolean' \
  "{{ $(call get test/plain) }}" --override-data '{"_overrides":{"featureFlags":{"test/plain":true}}}'
check_fails "layer named: _dynamic variant" 'feature flag "test/plain" (_dynamic.test/os.machine/bad.featureFlags.test/plain): setting "from"' \
  "{{ $(call get test/plain) }}" --override-data "$(variant machine bad)"
check_fails "layer named: definition default" 'feature flag "test/bad-definition" (_definitions.featureFlags.test/bad-definition.default): setting "l1.l2.l3" is a map nested too deep: maps nest at most 2 levels below settings' \
  "{{ $(call get test/bad-definition) }}"
check_fails "definition without a default value" '(_definitions.featureFlags.test/no-value.default) must be a map { value, settings } with a value' \
  "{{ $(call get test/no-value) }}"
check_fails "requires: a required flag is disabled" 'feature flag "test/needs" is enabled but requires "test/plain", which is disabled (value: false)' \
  "{{ $(call isEnabled test/needs) }}"
check "requires: passes when the required flag is enabled" "true" \
  "$(render "{{ $(call isEnabled test/needs) }}" --override-data "$(flag_override test/plain '{"value":true}')")"
check_fails "requires: checked through the chain" 'feature flag "test/needs" is enabled but requires "test/plain"' \
  "{{ $(call isEnabled test/needs-chain) }}"
check "requires: not checked while the flag is disabled" "false" "$(render "{{ $(call isEnabled test/needs-off) }}")"
check_fails "requires: circular" 'requires is circular (test/loop-a -> test/loop-b -> test/loop-a)' \
  "{{ $(call isEnabled test/loop-a) }}"
check_fails "setting helper: unknown key" 'feature flag "test/plain" has no setting "nope" (defined: count, from, items, on)' \
  "{{ $(call setting test/plain '"key" "nope"') }}"
check_fails "setting helper: type mismatch" 'feature flag "test/plain": setting "count" must be integer here, got string: "many"' \
  "{{ $(call setting test/plain '"key" "count" "type" "integer"') }}" --override-data "$(flag_override test/plain '{"settings":{"count":"many"}}')"
check_fails "setting helper: empty key" 'cdata/featureFlags/helpers/setting: key is required' \
  "{{ $(call setting test/plain '"key" ""') }}"
check_fails "setting helper: no key" 'cdata/featureFlags/helpers/setting: key is required' \
  "{{ $(call setting test/plain) }}"
log ""
log "-- content: .featureFlags/<flag>/<name>"
write src/.featureFlags/test/nested/part.tmpl <<'TMPL'
flat={{ includeTemplate "cdata/featureFlags/helpers/setting" (dict "context" . "flag" "test/nested" "key" "flat") }}
TMPL
write src/.featureFlags/test/nested/note.txt <<'TXT'
as is: {{ not rendered }}
TXT
write src/.featureFlags/test/nested/bare <<'TXT'
bare file
TXT
write src/.featureFlags/test/plain/part.txt <<'TXT'
plain is off
TXT
content() { printf 'includeTemplate "cdata/featureFlags/helpers/content" (dict "context" . "flag" "%s" "name" "%s")' "$1" "$2"; }
check "content: .tmpl is rendered with the root data" "[flat=1]" "$(render "[{{ $(content test/nested part) | trim }}]")"
check "content: .txt is included as is" "as is: {{ not rendered }}" "$(render "{{ $(content test/nested note) | trim }}")"
check "content: file without extension" "bare file" "$(render "{{ $(content test/nested bare) | trim }}")"
check "content: nothing while the flag is disabled" "[]" "$(render "[{{ $(content test/plain part) }}]")"
check "content: rendered once the flag is enabled" "plain is off" \
  "$(render "{{ $(content test/plain part) | trim }}" --override-data "$(flag_override test/plain '{"value":true}')")"
check_fails "content: missing file" 'feature flag "test/nested" has no content "nope" (looked for .featureFlags/test/nested/nope.tmpl' "{{ $(content test/nested nope) }}"
mkdir -p "$EXP_SRC/.featureFlags/test/nested/dir"
check_fails "content: a directory is not content" 'has no content "dir"' "{{ $(content test/nested dir) }}"
check_fails "content: name with a directory" 'content name "dir/note" must be a file name' "{{ $(content test/nested dir/note) }}"
check_fails "content: name leaves the flag directory" 'content name "../plain/part" must be' "{{ $(content test/nested ../plain/part) }}"
check_fails "content: name with an extension" 'content name "part.tmpl" must be' "{{ $(content test/nested part.tmpl) }}"
check_fails "content: no name" 'cdata/featureFlags/helpers/content: name is required' "{{ $(content test/nested '') }}"
check_fails "content: flag not defined" 'feature flag "test/nope" is not defined' "{{ $(content test/nope part) }}"
optional() { printf 'includeTemplate "cdata/featureFlags/helpers/content" (dict "context" . "flag" "%s" "name" "%s" "optional" true)' "$1" "$2"; }
check "content optional: missing file renders nothing" "[]" "$(render "[{{ $(optional test/nested nope) }}]")"
check "content optional: an existing file is rendered" "[flat=1]" "$(render "[{{ $(optional test/nested part) | trim }}]")"
check "content optional: nothing while the flag is disabled" "[]" "$(render "[{{ $(optional test/plain part) }}]")"
check_fails "content optional: a bad name still fails" 'content name "part.tmpl" must be' "{{ $(optional test/nested part.tmpl) }}"

check_fails "helper called without context" 'cdata/featureFlags helpers need (dict "context" . "flag"' \
  '{{ includeTemplate "cdata/featureFlags/helpers/get" "test/plain" }}'

log ""
log "-- list: every defined flag, resolved, sorted by name"
## list resolves every defined flag: a fixture without the failing ones above (requires loops)
write src/.chezmoidata/zz-test.yaml <<'YAML'
_definitions:
  featureFlags:
    test/b-on:
      description: b is on
      default:
        value: true
    test/a-off:
      description: a is off
      default:
        value: false
    test/c-int:
      default:
        value: 2
_dynamic:
  test/os:
    machine: {}
    machine/full: {}
YAML
list() { printf 'includeTemplate "cdata/featureFlags/helpers/list" (dict "context" . %s) | fromJson' "$1"; }
check "list: names, sorted" "config/directories kamontat/directory shell/zsh smartertravel/directory test/a-off test/b-on test/c-int vcs/git " \
  "$(render "{{ range $(list '') }}{{ .name }} {{ end }}")"
check "list: resolved like get (enabled, value, description)" \
  "config/directories=true:true kamontat/directory=true:true shell/zsh=true:true smartertravel/directory=false:false test/a-off=false:false:a is off test/b-on=true:true:b is on test/c-int=true:2: vcs/git=true:true " \
  "$(render "{{ range $(list '') }}{{ .name }}={{ .enabled }}:{{ .value }}{{ if hasPrefix \"test/\" .name }}:{{ .description }}{{ end }} {{ end }}")"
check "list enabled true: only enabled" "config/directories kamontat/directory shell/zsh test/b-on test/c-int vcs/git " \
  "$(render "{{ range $(list '"enabled" true') }}{{ .name }} {{ end }}")"
check "list enabled false: only disabled" "smartertravel/directory test/a-off " \
  "$(render "{{ range $(list '"enabled" false') }}{{ .name }} {{ end }}")"
check "list: follows the layers" "config/directories kamontat/directory shell/zsh test/a-off test/c-int vcs/git " \
  "$(render "{{ range $(list '"enabled" true') }}{{ .name }} {{ end }}" \
    --override-data '{"_overrides":{"featureFlags":{"test/a-off":{"value":true},"test/b-on":{"value":false}}}}')"
check "list: empty when nothing matches" "[]" \
  "$(render '{{ includeTemplate "cdata/featureFlags/helpers/list" (dict "context" . "enabled" false) }}' \
    --override-data '{"_overrides":{"featureFlags":{"test/a-off":{"value":true},"smartertravel/directory":{"value":true}}}}')"
check_fails "list: enabled must be a boolean" 'cdata/featureFlags/helpers/list: enabled must be true or false' \
  "{{ $(list '"enabled" "yes"') }}"
check_fails "list: needs the root data" 'cdata helpers need the root data' \
  '{{ includeTemplate "cdata/featureFlags/helpers/list" . }}'

finish
