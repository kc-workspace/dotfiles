#!/usr/bin/env bash

## Global settings helpers (home/.chezmoitemplates/cdata/settings): platform, profile name,
## variant, and the generic getter resolved through the same layers as flags.
## Uses fixture data added to a temp copy of home/.

# shellcheck disable=SC2016 # template and zsh text in single quotes is meant literally
# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "03 settings helpers"

use_source
use_config "test/os" "machine" "full"
write src/.chezmoidata/zz-test.yaml <<'YAML'
_base:
  settings:
    test: {from: base, keep: base, size: 3, items: [a, b], nested: {a: base, b: base}}
_dynamic:
  test/os:
    machine:
      settings:
        test: {from: name, nested: {b: name}}
    machine/lite: {}
    machine/full:
      settings:
        test: {from: variant, items: [c]}
    docker/lite: {}
YAML

helpers="cdata/settings/helpers"
## call <helper> [extra dict pairs] - template expression calling one helper (no braces)
call() {
  printf 'includeTemplate "%s/%s" (dict "context" . %s)' "$helpers" "$1" "${2:-}"
}
variant() {
  overrides "{\"settings\":{\"profile\":{\"name\":\"$1\",\"variant\":\"$2\"}}}"
}

log ""
log "-- platform, profile name, variant (plain strings)"
check "getPlatform" "test/os" "$(render "{{ $(call getPlatform) }}")"
check "getProfile" "machine" "$(render "{{ $(call getProfile) }}")"
check "getVariant" "full" "$(render "{{ $(call getVariant) }}")"
check "usable in a condition without fromJson" "yes" \
  "$(render "{{ if eq ($(call getVariant)) \"full\" }}yes{{ else }}no{{ end }}")"
check "follow --override-data" "docker lite" \
  "$(render "{{ $(call getProfile) }} {{ $(call getVariant) }}" --override-data "$(variant docker lite)")"
check "generic getter gives the same values" "test/os machine full" \
  "$(render "{{ $(call getVal '"key" "platform"') | fromJson }} {{ $(call getVal '"key" "profile.name"') | fromJson }} {{ $(call getVal '"key" (list "profile" "variant")') | fromJson }}")"

log ""
log "-- generic getter: later layer wins"
check "_base" "base" \
  "$(render "{{ $(call getVal '"key" "test.from"') | fromJson }}" --override-data "$(variant docker lite)")"
check "_dynamic.<platform>.<name> beats _base" "name" \
  "$(render "{{ $(call getVal '"key" "test.from"') | fromJson }}" --override-data "$(variant machine lite)")"
check "_dynamic.<platform>.<name>/<variant> beats <name>" "variant" \
  "$(render "{{ $(call getVal '"key" "test.from"') | fromJson }}")"
check "_overrides beats every layer (--override-data)" "override" \
  "$(render "{{ $(call getVal '"key" "test.from"') | fromJson }}" --override-data "$(overrides '{"settings":{"test":{"from":"override"}}}')")"
check "maps merge per key (nested too), a list is replaced" \
  '{"from":"variant","items":["c"],"keep":"base","nested":{"a":"base","b":"name"},"size":3}' \
  "$(render "{{ $(call getVal '"key" "test"') }}")"
check "integer stays an integer" "3 int64" \
  "$(render "{{ \$v := $(call getVal '"key" "test.size"') | fromJson }}{{ \$v }} {{ kindOf \$v }}")"
check "list stays a list" "c slice" \
  "$(render "{{ \$v := $(call getVal '"key" "test.items"') | fromJson }}{{ index \$v 0 }} {{ kindOf \$v }}")"
check "default when no layer sets the key" "10" \
  "$(render "{{ $(call getVal '"key" "test.missing" "default" 10') | fromJson }}")"
check "default is not used when a layer sets the key" "3" \
  "$(render "{{ $(call getVal '"key" "test.size" "default" 10') | fromJson }}")"

log ""
log "-- failures"
check_fails "key set by no layer, no default" 'settings.test.missing is not set in any layer' \
  "{{ $(call getVal '"key" "test.missing"') }}"
check_fails "empty key" 'cdata/settings/helpers/getVal: key is required' "{{ $(call getVal '"key" ""') }}"
check_fails "no key" 'cdata/settings/helpers/getVal: key is required' "{{ $(call getVal) }}"
check_fails "key with an empty part" 'cdata/settings/helpers/getVal: key is required' "{{ $(call getVal '"key" "test."') }}"
check_fails "variant without data" 'no data for profile machine/none on test/os (expected _dynamic.test/os.machine/none in .chezmoidata/dynamic/)' \
  "{{ $(call getVal '"key" "test.from"') }}" --override-data "$(variant machine none)"
check_fails "platform without data" 'no data for platform nope/os' \
  "{{ $(call getVal '"key" "test.from"') }}" --override-data "$(overrides '{"settings":{"platform":"nope/os"}}')"
check_fails "helper called without context" 'cdata helpers need the root data' \
  '{{ includeTemplate "cdata/settings/helpers/getPlatform" . }}'

## a config that was not written by this source's `chezmoi init` (e.g. from v1)
write chezmoi.yaml <<<'data: {}'
check_fails "config without saved answers" '_overrides.settings.platform is not set: run `chezmoi init`' \
  "{{ $(call getPlatform) }}"

finish
