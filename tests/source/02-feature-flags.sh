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
      spec:
        value: {type: bool, default: false}
        settings:
          from: {type: str, default: default}
          count: {type: int, default: 1}
          items: {type: list, items: str, default: [a, b]}
          on: {type: bool, default: false}
    test/layers:
      description: set by every layer
      spec:
        value: {type: str, default: false}
        settings:
          from: {type: str, default: default}
          keep: {type: str, default: default}
          count: {type: int, default: 1}
          items: {type: list, items: str, default: [a, b]}
    test/int: {spec: {value: {type: int, default: 2}}}
    test/zero: {spec: {value: {type: int, default: 0}}}
    test/float: {spec: {value: {type: int, default: 2.0}}}
    test/str: {spec: {value: {type: str, default: ""}}}
    test/needs:
      requires: ['test/plain']
      spec: {value: {type: bool, default: true}}
    test/needs-chain:
      requires: ['test/needs']
      spec: {value: {type: bool, default: true}}
    test/needs-off:
      requires: ['test/plain']
      spec: {value: {type: bool, default: false}}
    test/loop-a:
      requires: ['test/loop-b']
      spec: {value: {type: bool, default: true}}
    test/loop-b:
      requires: ['test/loop-a']
      spec: {value: {type: bool, default: true}}
    test/nested:
      description: nested settings
      spec:
        value: {type: bool, default: true}
        settings:
          flat: {type: int, default: 1}
          group.a: {type: str, default: default}
          group.keep: {type: str, default: default}
          group.inner.b: {type: str, default: default}
          group.inner.items: {type: list, items: str, default: [x, y]}
    test/map:
      spec:
        value: {type: bool, default: true}
        settings:
          labels: {type: map, items: int, default: {a: 1, b: 2}}
          group.names: {type: map, items: str, default: {}}
    test/spec-list:
      spec:
        value: {type: str, default: false, choices: [one, two]}
        settings:
          mode: {type: str, default: auto, choices: [auto, manual]}
          count: {type: int, default: 1}
          items: {type: list, items: str, default: [x]}
          group.kind: {type: str, default: a, choices: [a, b]}
          group.other: {type: int, default: 1}
    test/spec-int:
      spec:
        value: {type: int, default: 0, choices: [1, 3]}
        settings:
          level: {type: int, default: 2, choices: [2, 4]}
    test/spec-map:
      spec:
        value:
          type: str
          default: brew
          choices:
            brew: awscli
            apk: {name: aws-cli, deps: [py3, groff], opt: true}
            mise: {}
        settings:
          channel:
            type: str
            default: stable
            choices:
              stable: {}
              beta: {suffix: -beta}
    ## a broken definition fails when the flag is read: one per check below
    test/bad-setting-deep: {spec: {value: {type: bool, default: false}, settings: {a.b.c.d: {type: int, default: 1}}}}
    test/bad-setting-group-clash:
      spec:
        value: {type: bool, default: false}
        settings:
          title: {type: str, default: a}
          title.mode: {type: str, default: a}
    test/bad-setting-nested: {spec: {value: {type: bool, default: false}, settings: {group: {a: {type: int, default: 1}}}}}
    test/bad-setting-nested-scalar: {spec: {value: {type: bool, default: false}, settings: {history: {size: 1000}}}}
    test/bad-setting-typo: {spec: {value: {type: bool, default: false}, settings: {mode: {tpye: str, defualt: a}}}}
    test/bad-setting-no-type: {spec: {value: {type: bool, default: false}, settings: {labels: {items: int, default: {a: 1}}}}}
    ## an empty `requires:` (null) is no requirement
    test/requires-null: {requires: null, spec: {value: {type: bool, default: true}}}
    test/bad-no-spec: {description: x}
    test/bad-requires-string: {requires: test/plain, spec: {value: {type: bool, default: false}}}
    test/bad-requires-item: {requires: [1], spec: {value: {type: bool, default: false}}}
    test/bad-requires-self: {requires: [test/bad-requires-self], spec: {value: {type: bool, default: false}}}
    test/bad-requires-unknown: {requires: [test/plian], spec: {value: {type: bool, default: false}}}
    test/bad-old-default: {default: {value: false}}
    test/bad-key: {spec: {value: {type: bool, default: false}}, requirse: []}
    test/bad-spec-key: {spec: {values: {type: bool, default: false}}}
    test/bad-value-key: {spec: {value: {type: bool, default: false, choice: [a]}}}
    test/bad-value-type: {spec: {value: {type: string, default: ""}}}
    test/bad-value-no-default: {spec: {value: {type: bool}}}
    test/bad-value-bool-choices: {spec: {value: {type: bool, default: false, choices: [true]}}}
    test/bad-default: {spec: {value: {type: str, default: b, choices: [a]}}}
    test/bad-default-type: {spec: {value: {type: int, default: "1"}}}
    test/bad-setting-default: {spec: {value: {type: bool, default: false}, settings: {mode: {type: str, default: z, choices: [x, y]}}}}
    test/bad-setting-default-type: {spec: {value: {type: bool, default: false}, settings: {count: {type: int, default: "1"}}}}
    test/bad-setting-items-default: {spec: {value: {type: bool, default: false}, settings: {ports: {type: list, items: int, default: [1, "2"]}}}}
    test/bad-setting-key: {spec: {value: {type: bool, default: false}, settings: {mode: {type: str, default: a, choise: [a]}}}}
    test/bad-setting-type: {spec: {value: {type: bool, default: false}, settings: {mode: {type: float, default: 1}}}}
    test/bad-setting-no-default: {spec: {value: {type: bool, default: false}, settings: {mode: {type: str}}}}
    test/bad-setting-scalar: {spec: {value: {type: bool, default: false}, settings: {mode: a}}}
    test/bad-setting-empty-part: {spec: {value: {type: bool, default: false}, settings: {"a..b": {type: str, default: a}}}}
    test/bad-settings-empty: {spec: {value: {type: bool, default: false}, settings: {}}}
    test/bad-list-choices: {spec: {value: {type: bool, default: false}, settings: {names: {type: list, items: str, default: [], choices: [a]}}}}
    test/bad-list-no-items: {spec: {value: {type: bool, default: false}, settings: {names: {type: list, default: []}}}}
    test/bad-list-items-type: {spec: {value: {type: bool, default: false}, settings: {names: {type: list, items: list, default: []}}}}
    test/bad-scalar-items: {spec: {value: {type: bool, default: false}, settings: {mode: {type: str, default: a, items: str}}}}
    test/bad-bool-choices: {spec: {value: {type: bool, default: false}, settings: {on: {type: bool, default: true, choices: [true]}}}}
    test/bad-int-map: {spec: {value: {type: bool, default: false}, settings: {n: {type: int, default: 1, choices: {1: one}}}}}
    test/bad-scalar-choices: {spec: {value: {type: str, default: false, choices: a}}}
    test/bad-choice-too-deep: {spec: {value: {type: str, default: false, choices: {brew: {a: {b: 1}}}}}}
    test/bad-choice-map-item: {spec: {value: {type: str, default: false, choices: [a, {b: 1}]}}}
    test/bad-choice-type: {spec: {value: {type: int, default: 0, choices: [1, "2"]}}}
    test/bad-data-list: {spec: {value: {type: str, default: false, choices: {brew: [a, b]}}}}
    test/bad-data-null: {spec: {value: {type: str, default: false, choices: {brew: null}}}}
    test/bad-data-list-map: {spec: {value: {type: str, default: false, choices: {brew: {deps: [{a: 1}]}}}}}
    test/bad-off-listed: {spec: {value: {type: str, default: false, choices: [a, ""]}}}
    test/bad-off-listed-zero: {spec: {value: {type: int, default: false, choices: [1, 0]}}}
    test/bad-off-key: {spec: {value: {type: str, default: false, choices: {"": x, a: y}}}}
    test/bad-off-key-false:
      spec:
        value:
          type: str
          default: false
          choices:
            false: a
            x: b
    test/bad-off-key-zero:
      spec:
        value:
          type: str
          default: false
          choices:
            0: a
            x: b
    test/bad-empty-list: {spec: {value: {type: str, default: false, choices: []}}}
    test/bad-empty-map: {spec: {value: {type: bool, default: false}, settings: {mode: {type: str, default: a, choices: {}}}}}
_base:
  featureFlags:
    test/layers: {value: base, settings: {from: base}}
    test/nested: {settings: {group.a: base, group.inner.items: [z]}}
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
  "$(render "{{ $(call getSetting test/plain '"key" "from"') | fromJson }}")"
check "_base beats the default" "base" \
  "$(render "{{ $(call getSetting test/layers '"key" "from"') | fromJson }}" --override-data "$(variant docker lite)")"
check "_dynamic.<platform>.<name> beats _base" "name" \
  "$(render "{{ $(call getSetting test/layers '"key" "from"') | fromJson }}" --override-data "$(variant machine lite)")"
check "_dynamic.<platform>.<name>/<variant> beats <name>" "variant" \
  "$(render "{{ $(call getSetting test/layers '"key" "from"') | fromJson }}")"
check "_overrides beats every layer (--override-data)" "override" \
  "$(render "{{ $(call getSetting test/layers '"key" "from"') | fromJson }}" \
    --override-data "$(flag_override test/layers '{"settings":{"from":"override"}}')")"
check "settings merge per key, a list is replaced, value kept from _base" \
  '{"description":"set by every layer","enabled":true,"name":"test/layers","requires":[],"settings":{"count":2,"from":"variant","items":["c"],"keep":"default"},"value":"base"}' \
  "$(render "{{ \$f := $(call getObj test/layers) | fromJson }}{{ \$_ := unset \$f \"spec\" }}{{ \$f | toJson }}")"
check "_overrides replaces a list" '["x","y"]' \
  "$(render "{{ $(call getSetting test/layers '"key" "items"') }}" \
    --override-data "$(flag_override test/layers '{"settings":{"items":["x","y"]}}')")"
check "getObj returns an object" "variant 2 true" \
  "$(render "{{ \$f := $(call getObj test/layers) | fromJson }}{{ \$f.settings.from }} {{ \$f.settings.count }} {{ \$f.enabled }}")"

log ""
log "-- enabled rule: disabled when value is false, 0 or \"\""
## enabled <flag> <value json>: test/plain is bool, test/int int, test/str str
enabled() {
  render "{{ $(call isEnabled "$1") }}" --override-data "$(flag_override "$1" "{\"value\":$2}")"
}
check "value false" "false" "$(enabled test/plain 'false')"
check "value 0" "false" "$(enabled test/int '0')"
check 'value ""' "false" "$(enabled test/str '""')"
check "every off value on any type: false on an int flag" "false" "$(enabled test/int 'false')"
check 'every off value on any type: "" on a bool flag' "false" "$(enabled test/plain '""')"
check 'value "false" (a string)' "true" "$(enabled test/str '"false"')"
check 'value "0" (a string)' "true" "$(enabled test/str '"0"')"
check "value -1" "true" "$(enabled test/int '-1')"
check "value true" "true" "$(enabled test/plain 'true')"
check "value 1" "true" "$(enabled test/int '1')"
check 'value "x"' "true" "$(enabled test/str '"x"')"
check "value 0 written in YAML" "false" "$(render "{{ $(call isEnabled test/zero) }}")"
check "value 2 written in YAML" "true" "$(render "{{ $(call isEnabled test/int) }}")"
check "isEnabled | fromJson is a boolean" "bool off" \
  "$(render "{{ \$on := $(call isEnabled test/plain) | fromJson }}{{ kindOf \$on }} {{ if \$on }}on{{ else }}off{{ end }}")"
## disabled <flag> <value json>: isDisabled, the opposite of isEnabled
disabled() {
  render "{{ $(call isDisabled "$1") }}" --override-data "$(flag_override "$1" "{\"value\":$2}")"
}
check "isDisabled: value false, 0, \"\"" "true true true" "$(disabled test/plain 'false') $(disabled test/int '0') $(disabled test/str '""')"
check "isDisabled: value true, 1, \"0\" (a string)" "false false false" "$(disabled test/plain 'true') $(disabled test/int '1') $(disabled test/str '"0"')"
check "isDisabled: value 0 written in YAML" "true" "$(render "{{ $(call isDisabled test/zero) }}")"
check "isDisabled | fromJson is a boolean" "bool on" \
  "$(render "{{ \$off := $(call isDisabled test/plain) | fromJson }}{{ kindOf \$off }} {{ if \$off }}on{{ else }}off{{ end }}")"
check_fails "isDisabled: flag not in _definitions" 'feature flag "test/nope" is not defined' "{{ $(call isDisabled test/nope) }}"

log ""
log "-- types: boolean, integer, string; a list stays a list"
## kind <helper> <flag> [extra] [chezmoi args...] - "<value> <go kind>" after fromJson
kind() {
  local helper="$1" flag="$2" extra="${3:-}"
  shift 2
  [ "$#" -gt 0 ] && shift
  render "{{ \$v := $(call "$helper" "$flag" "$extra") | fromJson }}{{ \$v }} {{ kindOf \$v }}" "$@"
}
check "value: boolean" "false bool" "$(kind getVal test/plain)"
check "value: string" "base string" "$(kind getVal test/layers)"
check "value: integer from YAML (2, not 2.0)" "2 int64" "$(kind getVal test/int)"
check "value: integer helper output is 2" "2" "$(render "{{ $(call getVal test/int) }}")"
check "value: 2.0 in YAML is the integer 2" "2 int64" "$(kind getVal test/float)"
check "value: integer from --override-data (JSON)" "7 int64" \
  "$(kind getVal test/int "" --override-data "$(flag_override test/int '{"value":7}')")"
check "setting: integer from YAML" "2 int64" "$(kind getSetting test/layers '"key" "count"')"
check "setting: large integer is not 1e+06" "1000000 int64" \
  "$(kind getSetting test/plain '"key" "count"' --override-data "$(flag_override test/plain '{"settings":{"count":1000000}}')")"
check "setting: boolean" "false bool" "$(kind getSetting test/plain '"key" "on"')"
check "setting: string" "default string" "$(kind getSetting test/plain '"key" "from"')"
check "setting: list" "[a b] slice" "$(kind getSetting test/plain '"key" "items"')"
check "setting: list items can be ranged" "a,b," \
  "$(render "{{ range $(call getSetting test/plain '"key" "items"') | fromJson }}{{ . }},{{ end }}")"
check "setting: type check passes" "1" "$(render "{{ $(call getSetting test/plain '"key" "count" "type" "integer"') }}")"
check "setting: type takes the spec names too" "1" "$(render "{{ $(call getSetting test/plain '"key" "count" "type" "int"') }}")"
check_fails "setting: a spec name checks the type too" 'feature flag "test/plain": setting "count" must be string here, got integer: 1' \
  "{{ $(call getSetting test/plain '"key" "count" "type" "str"') }}"

log ""
log "-- validation: the render fails and names the flag, the layer and the allowed forms"
bad() {
  local name="$1" expected="$2" json="$3"
  check_fails "$name" "$expected" "{{ $(call getObj test/plain) }}" --override-data "$(flag_override test/plain "$json")"
}
check_fails "flag not in _definitions" 'feature flag "test/nope" is not defined' "{{ $(call isEnabled test/nope) }}"
check_fails "flag set in a layer but not in _definitions" 'feature flag "test/nope" is not defined' \
  "{{ $(call getObj test/nope) }}" --override-data "$(flag_override test/nope '{"value":true}')"
bad "value: list" 'feature flag "test/plain" (_overrides.featureFlags.test/plain): value must be a boolean, an integer or a string, got list' '{"value":[1]}'
bad "value: map" 'value must be a boolean, an integer or a string, got map' '{"value":{"a":1}}'
bad "value: null" 'value must be a boolean, an integer or a string, got null' '{"value":null}'
bad "value: non-integer number" 'value must be a boolean, an integer or a string, got non-integer number: 2.5' '{"value":2.5}'
bad "value: not of its type" 'feature flag "test/plain" (_overrides.featureFlags.test/plain): value must be off (false, 0 or "") or boolean (_definitions.featureFlags.test/plain.spec.value.type bool), got string: "x"' '{"value":"x"}'
check_fails "value: an integer flag takes no string" 'value must be off (false, 0 or "") or integer (_definitions.featureFlags.test/int.spec.value.type int), got string: "2"' \
  "{{ $(call getObj test/int) }}" --override-data "$(flag_override test/int '{"value":"2"}')"
bad "setting: map where the definition has a str" 'setting "from" must be string (_definitions.featureFlags.test/plain.spec.settings.from.type str), got map' '{"settings":{"from":{"a":1}}}'
bad "setting: list with a map" 'setting "items" must be a list of string (_definitions.featureFlags.test/plain.spec.settings.items.items str), got map at index 1' '{"settings":{"items":["a",{"b":1}]}}'
bad "setting: list with a list" 'setting "items" must be a list of string (_definitions.featureFlags.test/plain.spec.settings.items.items str), got list at index 0' '{"settings":{"items":[["a"]]}}'
bad "setting: list item of another type" 'setting "items" must be a list of string (_definitions.featureFlags.test/plain.spec.settings.items.items str), got integer at index 0: 1' '{"settings":{"items":[1,"a"]}}'
bad "setting: non-integer number" 'setting "count" must be integer (_definitions.featureFlags.test/plain.spec.settings.count.type int), got non-integer number' '{"settings":{"count":1.5}}'
bad "setting: key not in the definition" 'setting "nope" is not defined in _definitions.featureFlags.test/plain.spec.settings (defined: count, from, items, on)' '{"settings":{"nope":1}}'
bad "setting: dotted name not in the definition" 'setting "a.b" is not defined in _definitions.featureFlags.test/plain.spec.settings (defined: count, from, items, on)' '{"settings":{"a.b":1}}'
nested() { check_fails "$1" "$2" "{{ $(call getObj test/nested) }}" --override-data "$(flag_override test/nested "$3")"; }
check "nested: layers merge per setting name, each setting is replaced" \
  '{"flat":1,"group.a":"base","group.inner.b":"override","group.inner.items":["z"],"group.keep":"default"}' \
  "$(render "{{ ($(call getObj test/nested) | fromJson).settings | toJson }}" --override-data "$(flag_override test/nested '{"settings":{"group.inner.b":"override"}}')")"
check "nested: setting helper takes a dotted key" 'base ["z"] 1' \
  "$(render "{{ $(call getSetting test/nested '"key" "group.a" "type" "string"') | fromJson }} {{ $(call getSetting test/nested '"key" "group.inner.items" "type" "list"') }} {{ $(call getSetting test/nested '"key" "flat"') }}")"
check_fails "nested: a setting group is not a setting" 'feature flag "test/nested" has no setting "group.inner"' \
  "{{ $(call getSetting test/nested '"key" "group.inner"') }}"
check_fails "nested: setting helper, unknown nested key" 'feature flag "test/nested" has no setting "group.nope"' \
  "{{ $(call getSetting test/nested '"key" "group.nope"') }}"
nested "nested: key not in the definition" 'setting "group.nope" is not defined in _definitions.featureFlags.test/nested.spec.settings (defined: flat, group.a, group.inner.b, group.inner.items, group.keep)' '{"settings":{"group.nope":1}}'
nested "nested: key not in the definition (level 2)" 'setting "group.inner.c" is not defined' '{"settings":{"group.inner.c":1}}'
nested "nested: a nested map in a layer is not a setting" 'setting "group" is a setting group, not a setting; write each setting with its dotted name (group.a)' '{"settings":{"group":{"a":"x"}}}'
nested "nested: map where the definition has a str" 'setting "group.a" must be string (_definitions.featureFlags.test/nested.spec.settings.group.a.type str), got map' '{"settings":{"group.a":{"x":1}}}'
nested "nested: map at the third level" 'setting "group.inner.b" must be string (_definitions.featureFlags.test/nested.spec.settings.group.inner.b.type str), got map' '{"settings":{"group.inner.b":{"x":1}}}'
nested "nested: list with a map" 'setting "group.inner.items" must be a list of string (_definitions.featureFlags.test/nested.spec.settings.group.inner.items.items str), got map at index 0' '{"settings":{"group.inner.items":[{"a":1}]}}'
bad "setting: type differs from its type" 'feature flag "test/plain" (_overrides.featureFlags.test/plain): setting "count" must be integer (_definitions.featureFlags.test/plain.spec.settings.count.type int), got string: "many"' '{"settings":{"count":"many"}}'
bad "setting: list where the type is str" 'setting "from" must be string (_definitions.featureFlags.test/plain.spec.settings.from.type str), got list: ["a"]' '{"settings":{"from":["a"]}}'
bad "setting: boolean where the type is str" 'setting "from" must be string (_definitions.featureFlags.test/plain.spec.settings.from.type str), got boolean: true' '{"settings":{"from":true}}'
bad "setting: scalar where the type is list" 'setting "items" must be list (_definitions.featureFlags.test/plain.spec.settings.items.type list), got string: "a"' '{"settings":{"items":"a"}}'

log ""
log "-- map settings: keys are free (no dot), each value of the items type, replaced as a whole"
check "map: defaults" '{"group.names":{},"labels":{"a":1,"b":2}}' \
  "$(render "{{ ($(call getObj test/map) | fromJson).settings | toJson }}")"
check "map: a layer replaces the whole map" '{"b":3,"c":4}' \
  "$(render "{{ $(call getSetting test/map '"key" "labels" "type" "map"') }}" --override-data "$(flag_override test/map '{"settings":{"labels":{"b":3,"c":4}}}')")"
check "map: in a setting group" '{"x":"y"}' \
  "$(render "{{ $(call getSetting test/map '"key" "group.names"') }}" --override-data "$(flag_override test/map '{"settings":{"group.names":{"x":"y"}}}')")"
map_bad() { check_fails "$1" "$2" "{{ $(call getObj test/map) }}" --override-data "$(flag_override test/map "$3")"; }
map_bad "map: a value of another type" 'feature flag "test/map" (_overrides.featureFlags.test/map): setting "labels" must be a map of integer (_definitions.featureFlags.test/map.spec.settings.labels.items int), got string at key c: "4"' '{"settings":{"labels":{"c":"4"}}}'
map_bad "map: a key with a dot" 'setting "labels": a map key cannot contain a dot, got "b.c"' '{"settings":{"labels":{"b.c":2}}}'
map_bad "map: not a map" 'setting "labels" must be map (_definitions.featureFlags.test/map.spec.settings.labels.type map), got list' '{"settings":{"labels":[1]}}'
bad "settings: not a map" 'settings must be a map' '{"settings":[1]}'
bad "entry: unknown key" 'unknown key "valeu" (allowed: value, settings)' '{"valeu":true}'
check_fails "entry: not a map" 'must be a map { value, settings }, got boolean' \
  "{{ $(call getObj test/plain) }}" --override-data '{"_overrides":{"featureFlags":{"test/plain":true}}}'
check_fails "layer named: _dynamic variant" 'feature flag "test/plain" (_dynamic.test/os.machine/bad.featureFlags.test/plain): setting "from"' \
  "{{ $(call getObj test/plain) }}" --override-data "$(variant machine bad)"
check_fails "requires: a required flag is disabled" 'feature flag "test/needs" is enabled but requires "test/plain", which is disabled (value: false)' \
  "{{ $(call isEnabled test/needs) }}"
check "requires: passes when the required flag is enabled" "true" \
  "$(render "{{ $(call isEnabled test/needs) }}" --override-data "$(flag_override test/plain '{"value":true}')")"
check_fails "requires: checked through the chain" 'feature flag "test/needs" is enabled but requires "test/plain"' \
  "{{ $(call isEnabled test/needs-chain) }}"
check "requires: not checked while the flag is disabled" "false" "$(render "{{ $(call isEnabled test/needs-off) }}")"
check "requires: empty (null) is no requirement" "true" "$(render "{{ $(call isEnabled test/requires-null) }}")"
check_fails "requires: circular" 'requires is circular (test/loop-a -> test/loop-b -> test/loop-a)' \
  "{{ $(call isEnabled test/loop-a) }}"
check_fails "setting helper: unknown key" 'feature flag "test/plain" has no setting "nope" (defined: count, from, items, on)' \
  "{{ $(call getSetting test/plain '"key" "nope"') }}"
check_fails "setting helper: type mismatch" 'feature flag "test/plain": setting "count" must be string here, got integer: 1' \
  "{{ $(call getSetting test/plain '"key" "count" "type" "string"') }}"
check_fails "setting helper: empty key" 'cdata/featureFlags/helpers/getSetting: key is required' \
  "{{ $(call getSetting test/plain '"key" ""') }}"
check_fails "setting helper: no key" 'cdata/featureFlags/helpers/getSetting: key is required' \
  "{{ $(call getSetting test/plain) }}"
log ""
log "-- choices: allowed values of the value and of each setting (_definitions only)"
spec_bad() { check_fails "$1" "$2" "{{ $(call getObj "$3") }}" --override-data "$(flag_override "$3" "$4")"; }
spec_ok() { render "{{ $(call getVal "$1") }}" --override-data "$(flag_override "$1" "$2")"; }
spec_helper() { printf 'includeTemplate "%s/getSpec" (dict "context" . "flag" "%s" "key" "%s")' "$helpers" "$1" "$2"; }
check "choices: a listed value passes" '"two"' "$(spec_ok test/spec-list '{"value":"two"}')"
check "choices: a listed integer passes" "3" "$(spec_ok test/spec-int '{"value":3}')"
check "choices: off value false is always allowed" "false" "$(spec_ok test/spec-list '{"value":false}')"
check "choices: off value 0 is always allowed" "0" "$(spec_ok test/spec-list '{"value":0}')"
check 'choices: off value "" is always allowed' '""' "$(spec_ok test/spec-list '{"value":""}')"
check "choices: off value 0 of an int flag" "0" "$(spec_ok test/spec-int '{"value":0}')"
check "choices: a map key passes" '"apk"' "$(spec_ok test/spec-map '{"value":"apk"}')"
check "choices: a listed setting passes (setting group)" '{"count":1,"group.kind":"b","group.other":1,"items":["x"],"mode":"manual"}' \
  "$(render "{{ ($(call getObj test/spec-list) | fromJson).settings | toJson }}" --override-data "$(flag_override test/spec-list '{"settings":{"mode":"manual","group.kind":"b"}}')")"
check "choices: a listed integer setting passes" "4" \
  "$(render "{{ $(call getSetting test/spec-int '"key" "level"') }}" --override-data "$(flag_override test/spec-int '{"settings":{"level":4}}')")"
spec_bad "choices: value not listed" 'feature flag "test/spec-list" (_overrides.featureFlags.test/spec-list): value must be off (false, 0 or "") or one of "one", "two" (_definitions.featureFlags.test/spec-list.spec.value.choices), got "three"' \
  test/spec-list '{"value":"three"}'
spec_bad "choices: true is not a str" 'value must be off (false, 0 or "") or string (_definitions.featureFlags.test/spec-list.spec.value.type str), got boolean: true; true picks an installer only for tools/*, apps/* and packages/* flags' \
  test/spec-list '{"value":true}'
spec_bad "choices: integer value not listed" 'value must be off (false, 0 or "") or one of 1, 3 (_definitions.featureFlags.test/spec-int.spec.value.choices), got 2' \
  test/spec-int '{"value":2}'
spec_bad 'choices: the type counts ("3" is not 3)' 'value must be off (false, 0 or "") or integer (_definitions.featureFlags.test/spec-int.spec.value.type int), got string: "3"' \
  test/spec-int '{"value":"3"}'
spec_bad 'choices: the string "false" is not off' 'got "false"' test/spec-list '{"value":"false"}'
spec_bad "choices: value not a key of the map" 'feature flag "test/spec-map" (_overrides.featureFlags.test/spec-map): value must be off (false, 0 or "") or one of "apk", "brew", "mise" (_definitions.featureFlags.test/spec-map.spec.value.choices), got "apt"' \
  test/spec-map '{"value":"apt"}'
spec_bad "choices: setting not listed" 'feature flag "test/spec-list" (_overrides.featureFlags.test/spec-list): setting "mode" must be one of "auto", "manual" (_definitions.featureFlags.test/spec-list.spec.settings.mode.choices), got "other"' \
  test/spec-list '{"settings":{"mode":"other"}}'
spec_bad "choices: setting in a group not listed" 'setting "group.kind" must be one of "a", "b" (_definitions.featureFlags.test/spec-list.spec.settings.group.kind.choices), got "c"' \
  test/spec-list '{"settings":{"group.kind":"c"}}'
spec_bad "choices: setting not a key of the map" 'setting "channel" must be one of "beta", "stable" (_definitions.featureFlags.test/spec-map.spec.settings.channel.choices), got "nightly"' \
  test/spec-map '{"settings":{"channel":"nightly"}}'
spec_bad "choices: integer setting not listed" 'setting "level" must be one of 2, 4 (_definitions.featureFlags.test/spec-int.spec.settings.level.choices), got 3' \
  test/spec-int '{"settings":{"level":3}}'
spec_bad "choices: off values are not special for a setting" 'setting "mode" must be one of "auto", "manual" (_definitions.featureFlags.test/spec-list.spec.settings.mode.choices), got ""' \
  test/spec-list '{"settings":{"mode":""}}'
spec_bad "choices: the type is checked first" 'setting "mode" must be string (_definitions.featureFlags.test/spec-list.spec.settings.mode.type str), got boolean: true' \
  test/spec-list '{"settings":{"mode":true}}'
check_fails "choices: a _dynamic layer is named" 'feature flag "test/spec-list" (_dynamic.test/os.machine/full.featureFlags.test/spec-list): value must be off (false, 0 or "") or one of "one", "two"' \
  "{{ $(call getObj test/spec-list) }}" --override-data '{"_dynamic":{"test/os":{"machine/full":{"featureFlags":{"test/spec-list":{"value":"x"}}}}}}'
spec_bad "spec: a layer cannot set spec" 'feature flag "test/spec-list" (_overrides.featureFlags.test/spec-list): spec is set only in _definitions.featureFlags.test/spec-list.spec, not in a layer (allowed: value, settings)' \
  test/spec-list '{"spec":{"value":["x"]}}'

log ""
log "-- definition: the spec is checked when the flag is read"
## def_fails <name> <flag> <message part>: the message starts with the flag and the path
def_fails() { check_fails "$1" "feature flag \"$2\" (_definitions.featureFlags.$2$3" "{{ $(call getObj "$2") }}"; }
def_fails "no spec" test/bad-no-spec '.spec) must be a map { value, settings } with a value, got null'
def_fails "default is not a key (old syntax)" test/bad-old-default '): default is not a key of a definition; put each default in the spec (spec.value.default, spec.settings.<key>.default)'
def_fails "unknown key of a definition" test/bad-key '): unknown key "requirse" (allowed: description, requires, spec)'
def_fails "requires is a list" test/bad-requires-string '): requires must be a list of flag names, got string: "test/plain"'
def_fails "requires holds flag names" test/bad-requires-item '): requires must be a list of flag names, got integer at index 0: 1'
def_fails "requires does not list the flag itself" test/bad-requires-self '): requires lists the flag itself'
def_fails "requires names a defined flag (even while disabled)" test/bad-requires-unknown '): requires "test/plian", which is not defined in _definitions.featureFlags'
def_fails "unknown key of spec" test/bad-spec-key '.spec): unknown key "values" (allowed: value, settings)'
def_fails "unknown key of spec.value" test/bad-value-key '.spec.value): unknown key "choice" (allowed: type, default, choices)'
def_fails "value type not bool, int or str" test/bad-value-type '.spec.value): type must be bool, int or str, got "string"'
def_fails "value without a default" test/bad-value-no-default '.spec.value): default is required'
def_fails "a bool value has no choices" test/bad-value-bool-choices '.spec.value): a bool value has no choices'
def_fails "default value outside the choices" test/bad-default '.spec (defaults)): value must be off (false, 0 or "") or one of "a" (_definitions.featureFlags.test/bad-default.spec.value.choices), got "b"'
def_fails "default value of another type" test/bad-default-type '.spec (defaults)): value must be off (false, 0 or "") or integer (_definitions.featureFlags.test/bad-default-type.spec.value.type int), got string: "1"'
def_fails "default setting outside the choices" test/bad-setting-default '.spec (defaults)): setting "mode" must be one of "x", "y" (_definitions.featureFlags.test/bad-setting-default.spec.settings.mode.choices), got "z"'
def_fails "default setting of another type" test/bad-setting-default-type '.spec (defaults)): setting "count" must be integer (_definitions.featureFlags.test/bad-setting-default-type.spec.settings.count.type int), got string: "1"'
def_fails "default list item of another type" test/bad-setting-items-default '.spec (defaults)): setting "ports" must be a list of integer (_definitions.featureFlags.test/bad-setting-items-default.spec.settings.ports.items int), got string at index 1: "2"'
def_fails "unknown key of a setting" test/bad-setting-key '.spec.settings.mode): unknown key "choise" (allowed: type, default, choices, items)'
def_fails "setting type not known" test/bad-setting-type '.spec.settings.mode): type must be bool, int, str, list or map, got "float"'
def_fails "setting without a default" test/bad-setting-no-default '.spec.settings.mode): default is required'
def_fails "a setting is a map" test/bad-setting-scalar '.spec.settings.mode) must be a setting { type, default }, got string: "a"'
def_fails "a setting name with an empty part" test/bad-setting-empty-part '.spec.settings.a..b): a setting name is 1 to 3 parts joined by a dot ("keymap", "history.size")'
def_fails "a setting name with more than 3 parts" test/bad-setting-deep '.spec.settings.a.b.c.d): a setting name is 1 to 3 parts joined by a dot'
def_fails "a setting name is not also a setting group" test/bad-setting-group-clash '.spec.settings.title): a setting name cannot also be a setting group ("title.mode")'
def_fails "a nested map is not a setting group" test/bad-setting-nested '.spec.settings.group) is a setting group, not a setting; write each setting with its dotted name (group.a)'
def_fails "a nested map of plain values: unknown key" test/bad-setting-nested-scalar '.spec.settings.history): unknown key "size" (allowed: type, default, choices, items)'
def_fails "a typo in a setting key is an unknown key, not a setting group" test/bad-setting-typo '.spec.settings.mode): unknown key "defualt" (allowed: type, default, choices, items)'
def_fails "a setting without a type gets no dotted-name hint" test/bad-setting-no-type '.spec.settings.labels): type must be bool, int, str, list or map, got null'
def_fails "empty settings" test/bad-settings-empty '.spec.settings) is empty: define at least one setting (or drop the key)'
def_fails "a list setting has no choices" test/bad-list-choices '.spec.settings.names): a list setting has no choices (choices are for int and str)'
def_fails "a list setting needs items" test/bad-list-no-items '.spec.settings.names): a list setting needs items, the type of each item: bool, int or str, got null'
def_fails "items is a scalar type" test/bad-list-items-type '.spec.settings.names): a list setting needs items, the type of each item: bool, int or str, got "list"'
def_fails "items only on a list or a map" test/bad-scalar-items '.spec.settings.mode): items is for a list or a map setting, not str'
def_fails "a bool setting has no choices" test/bad-bool-choices '.spec.settings.on): a bool setting has no choices'
def_fails "map choices need type str" test/bad-int-map '.spec.settings.n): map choices need type str, their keys are strings (use a list otherwise)'
def_fails "choices are a list or a map" test/bad-scalar-choices '.spec.value.choices) must be a list of the allowed values or a map from allowed value to its data, got string: "a"'
def_fails "data of a choice nested too deep" test/bad-choice-too-deep '.spec.value.choices): data brew.a is a map nested too deep'
def_fails "list choices with a map item" test/bad-choice-map-item '.spec.value.choices) must be a list of string values (type str), got map at index 1'
def_fails "list choices of another type" test/bad-choice-type '.spec.value.choices) must be a list of integer values (type int), got string at index 1: "2"'
def_fails "data of a choice is not a list" test/bad-data-list '.spec.value.choices): data of "brew" must be a scalar or a map of scalars and lists of scalars ({} for no data), got list'
def_fails "data of a choice is not null" test/bad-data-null '.spec.value.choices): data of "brew" must be a scalar or a map of scalars and lists of scalars ({} for no data), got null'
def_fails "list in the data holds scalars" test/bad-data-list-map '.spec.value.choices): data brew.deps must be a list of scalars, got map at index 0'
def_fails 'an off value is never listed ("")' test/bad-off-listed '.spec.value.choices) lists "" at index 1: the off values false, 0 and "" are always allowed and never listed'
def_fails "an off value is never listed (0)" test/bad-off-listed-zero '.spec.value.choices) lists 0 at index 1: the off values'
def_fails "an off value is never a key" test/bad-off-key '.spec.value.choices) has the key "": the off values'
def_fails 'false as a map key (YAML makes it "false")' test/bad-off-key-false '.spec.value.choices) has the key "false": the off values false, 0 and "" are always allowed and never listed'
def_fails '0 as a map key (YAML makes it "0")' test/bad-off-key-zero '.spec.value.choices) has the key "0": the off values false, 0 and "" are always allowed and never listed'
def_fails "empty list choices" test/bad-empty-list '.spec.value.choices) is empty: list at least one allowed value'
def_fails "empty map choices" test/bad-empty-map '.spec.settings.mode.choices) is empty: list at least one allowed value'

log ""
log "-- spec helper: data of the current choice"
check "get returns the spec" '{"settings":{"channel":{"choices":{"beta":{"suffix":"-beta"},"stable":{}},"default":"stable","type":"str"}},"value":{"choices":{"apk":{"deps":["py3","groff"],"name":"aws-cli","opt":true},"brew":"awscli","mise":{}},"default":"brew","type":"str"}}' \
  "$(render "{{ ($(call getObj test/spec-map) | fromJson).spec | toJson }}")"
check "getSpec: scalar data of the choice" '"awscli"' "$(render "{{ $(spec_helper test/spec-map value) }}")"
check "getSpec: map data of the choice" '{"deps":["py3","groff"],"name":"aws-cli","opt":true}' \
  "$(render "{{ $(spec_helper test/spec-map value) }}" --override-data "$(flag_override test/spec-map '{"value":"apk"}')")"
check "getSpec: data comes back typed after fromJson" "aws-cli py3 true" \
  "$(render "{{ \$d := $(spec_helper test/spec-map value) | fromJson }}{{ \$d.name }} {{ index \$d.deps 0 }} {{ \$d.opt }}" --override-data "$(flag_override test/spec-map '{"value":"apk"}')")"
check "getSpec: {} for a choice without data" "{}" \
  "$(render "{{ $(spec_helper test/spec-map value) }}" --override-data "$(flag_override test/spec-map '{"value":"mise"}')")"
check "getSpec: nothing for an off value" "[]" \
  "$(render "[{{ $(spec_helper test/spec-map value) }}]" --override-data "$(flag_override test/spec-map '{"value":false}')")"
check "getSpec: data of a setting choice" '{"suffix":"-beta"}' \
  "$(render "{{ $(spec_helper test/spec-map settings.channel) }}" --override-data "$(flag_override test/spec-map '{"settings":{"channel":"beta"}}')")"
check "getSpec: nothing for list choices (value)" "[]" \
  "$(render "[{{ $(spec_helper test/spec-list value) }}]" --override-data "$(flag_override test/spec-list '{"value":"one"}')")"
check "getSpec: nothing for list choices (setting group)" "[]" "$(render "[{{ $(spec_helper test/spec-list settings.group.kind) }}]")"
check_fails "getSpec: a setting without choices" 'feature flag "test/spec-list" has no choices for "settings.count" (_definitions.featureFlags.test/spec-list.spec.settings.count.choices)' \
  "{{ $(spec_helper test/spec-list settings.count) }}"
check_fails "getSpec: a setting group has no choices" 'feature flag "test/spec-list" has no choices for "settings.group"' \
  "{{ $(spec_helper test/spec-list settings.group) }}"
check_fails "getSpec: an unknown setting" 'feature flag "test/spec-list" has no choices for "settings.nope"' \
  "{{ $(spec_helper test/spec-list settings.nope) }}"
check_fails "getSpec: a value without choices" 'feature flag "test/plain" has no choices for "value"' "{{ $(spec_helper test/plain value) }}"
check_fails "getSpec: key is value or settings.<setting>" 'cdata/featureFlags/helpers/getSpec: key must be "value" or "settings.<setting>" (feature flag "test/spec-list")' \
  "{{ $(spec_helper test/spec-list mode) }}"
check_fails "getSpec: key settings alone" 'key must be "value" or "settings.<setting>"' "{{ $(spec_helper test/spec-list settings) }}"

log ""
log "-- getFile, getEnabledFile, getDisabledFile: .featureFlags/<flag>/<name>"
write src/.featureFlags/test/nested/part.tmpl <<'TMPL'
flat={{ includeTemplate "cdata/featureFlags/helpers/getSetting" (dict "context" . "flag" "test/nested" "key" "flat") }}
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
content() { printf 'includeTemplate "cdata/featureFlags/helpers/getFile" (dict "context" . "flag" "%s" "name" "%s")' "$1" "$2"; }
check "content: .tmpl is rendered with the root data" "[flat=1]" "$(render "[{{ $(content test/nested part) | trim }}]")"
check "content: .txt is included as is" "as is: {{ not rendered }}" "$(render "{{ $(content test/nested note) | trim }}")"
check "content: file without extension" "bare file" "$(render "{{ $(content test/nested bare) | trim }}")"
check "getFile: rendered while the flag is disabled too" "plain is off" "$(render "{{ $(content test/plain part) | trim }}")"
check "getFile: rendered while the flag is enabled" "plain is off" \
  "$(render "{{ $(content test/plain part) | trim }}" --override-data "$(flag_override test/plain '{"value":true}')")"
## state_file <helper> <flag> <name> [optional] - call getEnabledFile or getDisabledFile
state_file() {
  printf 'includeTemplate "cdata/featureFlags/helpers/%s" (dict "context" . "flag" "%s" "name" "%s"%s)' "$1" "$2" "$3" "${4:+ \"optional\" true}"
}
plain_on="$(flag_override test/plain '{"value":true}')"
check "getEnabledFile: nothing while the flag is disabled" "[]" "$(render "[{{ $(state_file getEnabledFile test/plain part) }}]")"
check "getEnabledFile: the file while the flag is enabled" "[plain is off]" \
  "$(render "[{{ $(state_file getEnabledFile test/plain part) | trim }}]" --override-data "$plain_on")"
check "getDisabledFile: the file while the flag is disabled" "[plain is off]" \
  "$(render "[{{ $(state_file getDisabledFile test/plain part) | trim }}]")"
check "getDisabledFile: nothing while the flag is enabled" "[]" \
  "$(render "[{{ $(state_file getDisabledFile test/plain part) }}]" --override-data "$plain_on")"
check "getEnabledFile: a .tmpl is rendered with the root data" "[flat=1]" \
  "$(render "[{{ $(state_file getEnabledFile test/nested part) | trim }}]")"
check "getEnabledFile, getDisabledFile optional: a missing file renders nothing" "[][]" \
  "$(render "[{{ $(state_file getEnabledFile test/nested nope yes) }}][{{ $(state_file getDisabledFile test/plain nope yes) }}]")"
check_fails "getEnabledFile: a bad name fails while the flag is disabled too" 'content name "part.tmpl" must be' \
  "{{ $(state_file getEnabledFile test/plain part.tmpl) }}"
check_fails "getDisabledFile: a missing file fails while the flag is enabled too" 'has no content "nope"' \
  "{{ $(state_file getDisabledFile test/nested nope) }}"
check_fails "getEnabledFile: flag not defined" 'feature flag "test/nope" is not defined' "{{ $(state_file getEnabledFile test/nope part) }}"
check_fails "content: missing file" 'feature flag "test/nested" has no content "nope" (looked for .featureFlags/test/nested/nope.tmpl' "{{ $(content test/nested nope) }}"
mkdir -p "$EXP_SRC/.featureFlags/test/nested/dir"
check_fails "content: a directory is not content" 'has no content "dir"' "{{ $(content test/nested dir) }}"
check_fails "content: name with a directory" 'content name "dir/note" must be a file name' "{{ $(content test/nested dir/note) }}"
check_fails "content: name leaves the flag directory" 'content name "../plain/part" must be' "{{ $(content test/nested ../plain/part) }}"
check_fails "content: name with an extension" 'content name "part.tmpl" must be' "{{ $(content test/nested part.tmpl) }}"
check_fails "content: no name" 'cdata/featureFlags/helpers/getFile: name is required' "{{ $(content test/nested '') }}"
check_fails "content: flag not defined" 'feature flag "test/nope" is not defined' "{{ $(content test/nope part) }}"
optional() { printf 'includeTemplate "cdata/featureFlags/helpers/getFile" (dict "context" . "flag" "%s" "name" "%s" "optional" true)' "$1" "$2"; }
check "content optional: missing file renders nothing" "[]" "$(render "[{{ $(optional test/nested nope) }}]")"
check "content optional: an existing file is rendered" "[flat=1]" "$(render "[{{ $(optional test/nested part) | trim }}]")"
check "content optional: rendered while the flag is disabled too" "plain is off" "$(render "{{ $(optional test/plain part) | trim }}")"
check_fails "content optional: a bad name still fails" 'content name "part.tmpl" must be' "{{ $(optional test/nested part.tmpl) }}"

check_fails "helper called without context" 'cdata/featureFlags helpers need (dict "context" . "flag"' \
  '{{ includeTemplate "cdata/featureFlags/helpers/getObj" "test/plain" }}'

log ""
log "-- list: the names of the defined flags, sorted, filtered by enabled and namespace"
## list resolves every defined flag: a fixture without the failing ones above (requires loops)
write src/.chezmoidata/zz-test.yaml <<'YAML'
_definitions:
  featureFlags:
    test/b-on:
      description: b is on
      spec:
        value:
          type: bool
          default: true
    test/a-off:
      description: a is off
      spec:
        value:
          type: bool
          default: false
    test/c-int:
      spec:
        value:
          type: int
          default: 2
_dynamic:
  test/os:
    machine: {}
    machine/full: {}
YAML
list() { printf 'includeTemplate "cdata/featureFlags/helpers/list" (dict "context" . %s) | fromJson' "$1"; }
check "list: names, sorted" '["config/directories","kamontat/directory","shell/zsh","smartertravel/directory","test/a-off","test/b-on","test/c-int","tools/mise","tools/neovim","vcs/git"]' \
  "$(render "{{ $(list '') | toJson }}")"
check "list: names only (strings), read the object with getObj" "string a is off" \
  "$(render "{{ \$n := index ($(list '"namespace" "test"')) 0 }}{{ kindOf \$n }} {{ (includeTemplate \"cdata/featureFlags/helpers/getObj\" (dict \"context\" . \"flag\" \$n) | fromJson).description }}")"
check "list enabled true: only enabled" "config/directories kamontat/directory shell/zsh smartertravel/directory test/b-on test/c-int tools/mise tools/neovim vcs/git " \
  "$(render "{{ range $(list '"enabled" true') }}{{ . }} {{ end }}")"
check "list enabled false: only disabled" "test/a-off " \
  "$(render "{{ range $(list '"enabled" false') }}{{ . }} {{ end }}")"
check "list namespace: only that namespace" "tools/mise tools/neovim " \
  "$(render "{{ range $(list '"namespace" "tools"') }}{{ . }} {{ end }}")"
check "list namespace: the whole first part, not a prefix of it" "[]" \
  "$(render "{{ $(list '"namespace" "tool"') | toJson }}")"
check "list namespace and enabled: both filters" "test/b-on test/c-int |test/a-off " \
  "$(render "{{ range $(list '"namespace" "test" "enabled" true') }}{{ . }} {{ end }}|{{ range $(list '"namespace" "test" "enabled" false') }}{{ . }} {{ end }}")"
check "list namespace: an unknown namespace is empty" "[]" \
  "$(render "{{ $(list '"namespace" "nope"') | toJson }}")"
check "list: follows the layers" "config/directories kamontat/directory shell/zsh smartertravel/directory test/a-off test/c-int tools/mise tools/neovim vcs/git " \
  "$(render "{{ range $(list '"enabled" true') }}{{ . }} {{ end }}" \
    --override-data '{"_overrides":{"featureFlags":{"test/a-off":{"value":true},"test/b-on":{"value":false}}}}')"
check "list: empty when nothing matches" "[]" \
  "$(render '{{ includeTemplate "cdata/featureFlags/helpers/list" (dict "context" . "enabled" false) }}' \
    --override-data "$(flag_override test/a-off '{"value":true}')")"
check_fails "list: enabled must be a boolean" 'cdata/featureFlags/helpers/list: enabled must be true or false' \
  "{{ $(list '"enabled" "yes"') }}"
nsbad='cdata/featureFlags/helpers/list: namespace must be lowercase letters, digits and `-` (the first part of a flag name, "tools"), got'
check_fails "list: namespace without /" "$nsbad \"tools/mise\"" "{{ $(list '"namespace" "tools/mise"') }}"
check_fails "list: namespace not empty" "$nsbad \"\"" "{{ $(list '"namespace" ""') }}"
check_fails "list: namespace is a string" "$nsbad 1" "{{ $(list '"namespace" 1') }}"
check_fails "list: namespace in uppercase" "$nsbad \"TOOLS\"" "{{ $(list '"namespace" "TOOLS"') }}"
check_fails "list: namespace with a space" "$nsbad \"my tools\"" "{{ $(list '"namespace" "my tools"') }}"
check_fails "list: namespace with _" "$nsbad \"my_tools\"" "{{ $(list '"namespace" "my_tools"') }}"
check "list: a valid namespace with digits and - that no flag has: []" "[]" \
  "$(render "{{ $(list '"namespace" "no-such-2"') | toJson }}")"
check_fails "list: an unknown key (enable, not enabled)" \
  'cdata/featureFlags/helpers/list: unknown key "enable" (keys: context, enabled, namespace)' "{{ $(list '"enable" true') }}"
check_fails "list: every unknown key is named" 'unknown key "flag, ns"' "{{ $(list '"ns" "tools" "flag" "x"') }}"
validate_flags='{{ includeTemplate "cdata/featureFlags/helpers/validate" (dict "context" .) }}'
check "validate: passes on this data" "[]" "$(render "[$validate_flags]")"
check_fails "validate: a spec is checked in an inactive layer" 'feature flag "shell/zsh" (_dynamic.test/other.machine.featureFlags.shell/zsh): setting "keymap" must be one of "auto", "emacs", "vi" (_definitions.featureFlags.shell/zsh.spec.settings.keymap.choices), got "nano"' \
  "$validate_flags" --override-data '{"_dynamic":{"test/other":{"machine":{"featureFlags":{"shell/zsh":{"settings":{"keymap":"nano"}}}}}}}'
check_fails "validate: the spec of a definition is checked" 'feature flag "test/a-off" (_definitions.featureFlags.test/a-off.spec.settings.nope) must be a setting { type, default }, got list' \
  "$validate_flags" --override-data '{"_definitions":{"featureFlags":{"test/a-off":{"spec":{"settings":{"nope":[1]}}}}}}'
check_fails "validate: the defaults are checked against the spec" 'feature flag "test/a-off" (_definitions.featureFlags.test/a-off.spec (defaults)): value must be off (false, 0 or "") or one of "x"' \
  "$validate_flags" --override-data '{"_definitions":{"featureFlags":{"test/a-off":{"spec":{"value":{"type":"str","default":"y","choices":["x"]}}}}}}'
check_fails "list: needs the root data" 'cdata helpers need the root data' \
  '{{ includeTemplate "cdata/featureFlags/helpers/list" . }}'

log ""
log "-- _definitions/featureFlags/_example.yaml: every form, commented out; valid data uncommented"
example="$EXP_SRC/.chezmoidata/_definitions/featureFlags/_example.yaml"
use_source
use_config "linux/alpine" "docker" "lite"
check "every line is a comment or blank" "" "$(grep -vn -e '^#' -e '^$' "$example")"
check "chezmoi reads no data from it: no example flag" "false" \
  "$(render '{{ hasKey ._definitions.featureFlags "example/switch" }}')"
## uncomment: drop the leading "# " of each commented-out line (## lines are documentation)
sed -E '/^##/! s/^# ?//' "$example" >"$example.new" && mv "$example.new" "$example"
check "uncommented: validate passes on every definition and layer entry" "[]" "$(render "[$validate_flags]")"
## ex <flag> <setting|""> [chezmoi args...] - the value (setting "") or a setting of an example flag
ex() {
  local flag="$1" key="$2"
  shift 2
  if [ -z "$key" ]; then
    render "{{ includeTemplate \"cdata/featureFlags/helpers/getVal\" (dict \"context\" . \"flag\" \"$flag\") }}" "$@"
  else
    render "{{ includeTemplate \"cdata/featureFlags/helpers/getSetting\" (dict \"context\" . \"flag\" \"$flag\" \"key\" \"$key\") }}" "$@"
  fi
}
check "uncommented: _base enables example/switch" "true" "$(ex example/switch "")"
check "uncommented: a _base setting beats the default, the other default stays" "5000 true" \
  "$(ex example/settings history.size) $(ex example/settings history.shared)"
check "uncommented: the _dynamic profile name layer sets a map choice" '"vi" {"bindkey":"-v"}' \
  "$(ex example/choices keymap) $(render '{{ includeTemplate "cdata/featureFlags/helpers/getSpec" (dict "context" . "flag" "example/choices" "key" "settings.keymap") }}')"
check "uncommented: the _dynamic profile layer names the install method" '"apk" 2' \
  "$(ex tools/example "" --override-data "$(profile_override linux/alpine docker none)") $(ex example/level "" --override-data "$(profile_override linux/alpine docker none)")"
check "uncommented: _overrides wins, a map setting is replaced as a whole" '"safe" {"EDITOR":"nvim"}' \
  "$(ex example/mode "") $(ex example/settings env)"

log ""
log "-- reserved file names: a leading _ (kdf commands read them), refused by getFile"
check "the only reserved file is _verify.tmpl" "" \
  "$(find "$REPO/home/.featureFlags" -name '_*' ! -name '_verify.tmpl' | sed "s|^$REPO/||")"
check_fails "getFile refuses a reserved name" 'content name "_verify" must be a file name of letters, digits, `-` and `_` that does not start with `_`' \
  '{{ includeTemplate "cdata/featureFlags/helpers/getFile" (dict "context" . "flag" "shell/zsh" "name" "_verify") }}'

log ""
log "-- managed templates call a helper once per file, never in a loop over names"
## outside .chezmoitemplates/: no `range list ...`, and every getFile call names its file literally
check "no range over a list of names" "" \
  "$(grep -rln --exclude-dir=.chezmoitemplates 'range list' "$REPO/home" | sed "s|^$REPO/||")"
check "getFile names are literal" "" \
  "$(grep -rn --exclude-dir=.chezmoitemplates 'helpers/getFile' "$REPO/home" | grep -v '"name" "[A-Za-z0-9_-]*"' | sed "s|^$REPO/||")"

finish
