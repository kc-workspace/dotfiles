#!/usr/bin/env bash

## Installs: the tools/* flags (tools/mise, tools/neovim), the installers of each platform
## (_definitions.platforms.<platform>.installers), the install method (true picks the first
## installer of the platform that the flag supports, a string names one), and per installer the
## state file ~/.local/share/kdf/dependencies-<installer>.<ext> and the script
## home/.chezmoiscripts/run_onchange_after_dependencies-<installer>.sh.tmpl, both rendered from
## cdata/dependencies/helpers/render<Installer>. Rendering works everywhere. The apply path needs the
## sandbox marker (and installs for real with the platform's package manager), so it runs only in
## the sandbox; on the host every target, scripts included, is ignored (01).

# shellcheck disable=SC2016 # template and shell text in single quotes is meant literally
# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "11 installs (tools/*, installers, dependencies state files and scripts)"

use_source
use_config "linux/alpine" "docker" "lite"

## state <installer> [chezmoi args...] - render the real state file template of the installer
state() {
  local installer="$1" file
  shift
  file="$(cd "$EXP_SRC/dot_local/share/kdf" && ls "dependencies-$installer".*.tmpl)"
  cz execute-template "$@" <"$EXP_SRC/dot_local/share/kdf/$file"
}
## state_lines <installer> [chezmoi args...] - the data lines of the state file (not the ## header
## or blank lines), each followed by "|"
state_lines() {
  state "$@" | grep -v -e '^## ~' -e '^## [a-zA-Z(`"]' -e '^$' | tr '\n' '|'
}
## render_helper <installer> - the name of its render helper (apk: renderApk)
render_helper() {
  printf 'render%s%s' "$(printf '%s' "${1:0:1}" | tr '[:lower:]' '[:upper:]')" "${1:1}"
}
## lines_of <installer> [chezmoi args...] - what cdata/dependencies/helpers/render<Installer> renders,
## each line followed by "|"
lines_of() {
  local installer="$1" out
  shift
  out="$(render "{{ includeTemplate \"cdata/dependencies/helpers/$(render_helper "$installer")\" (dict \"context\" .) }}" "$@")"
  [ -z "$out" ] || printf '%s\n' "$out" | tr '\n' '|'
}
## script <installer> [chezmoi args...] - render the real script template of the installer
script() {
  local installer="$1"
  shift
  cz execute-template "$@" <"$EXP_SRC/.chezmoiscripts/run_onchange_after_dependencies-$installer.sh.tmpl"
}
## method <flag> [chezmoi args...] - the install method of the flag (JSON)
method() {
  local flag="$1"
  shift
  render "{{ includeTemplate \"cdata/dependencies/helpers/getMethod\" (dict \"context\" . \"flag\" \"$flag\") }}" "$@"
}
## used [chezmoi args...] - the installers of the platform that an enabled flag installs with, in
## platform order (JSON)
used() {
  render '{{ $used := list }}{{ range includeTemplate "cdata/dependencies/internal/installers" (dict "context" .) | fromJson }}{{ if includeTemplate "cdata/dependencies/helpers/list" (dict "context" $ "installer" .) | fromJson }}{{ $used = append $used . }}{{ end }}{{ end }}{{ $used | toJson }}' "$@"
}
## hash_of <rendered script> - its "## dependencies hash:" value
hash_of() {
  sed -n 's/^## dependencies hash: //p' <<<"$1"
}
## sha_lines <installer> [chezmoi args...] - sha256 of the helper's lines, each ending with a newline
sha_lines() {
  lines_of "$@" | tr '|' '\n' | { sha256sum 2>/dev/null || shasum -a 256; } | cut -d' ' -f1
}

log ""
log "-- definitions"
check "installers: darwin" '["brew","mise","zinit"]' \
  "$(render '{{ index ._definitions.platforms "darwin" "installers" | toJson }}')"
for platform in linux/ubuntu linux/debian; do
  check "installers: $platform" '["apt","mise","zinit"]' \
    "$(render "{{ index ._definitions.platforms \"$platform\" \"installers\" | toJson }}")"
done
check "installers: linux/alpine" '["apk","mise","zinit"]' \
  "$(render '{{ index ._definitions.platforms "linux/alpine" "installers" | toJson }}')"
check "every platform of _dynamic has installers" "darwin linux/alpine linux/debian linux/ubuntu " \
  "$(render '{{ range keys ._dynamic | sortAlpha }}{{ if index $._definitions.platforms . "installers" }}{{ . }} {{ end }}{{ end }}')"
check "internal: installers of the platform" '["apk","mise","zinit"]' \
  "$(render '{{ includeTemplate "cdata/dependencies/internal/installers" (dict "context" .) }}')"
check "tools off by default (the definitions)" "false false" \
  "$(render '{{ index ._definitions.featureFlags "tools/mise" "spec" "value" "default" }} {{ index ._definitions.featureFlags "tools/neovim" "spec" "value" "default" }}')"
check "tools/mise: brew, apk, apt (extrepo)" '{"apk":"mise","apt":{"extrepo":"mise","name":"mise"},"brew":"mise"}' \
  "$(render '{{ index ._definitions.featureFlags "tools/mise" "spec" "value" "choices" | toJson }}')"
check "tools/neovim: brew, apt, apk, mise (not on alpine)" '{"apk":"neovim","apt":"neovim","brew":"neovim","mise":{"excludePlatforms":["linux/alpine"],"excludeReason":"mise has no musl build of neovim","name":"neovim"}}' \
  "$(render '{{ index ._definitions.featureFlags "tools/neovim" "spec" "value" "choices" | toJson }}')"

log ""
log "-- order: system installer, then mise, then zinit; the script names sort the same way"
## chezmoi runs scripts in the order of their target names: dependencies-<installer> sorts like the
## installers of every platform, so the system installer script runs before dependencies-mise
for platform in darwin linux/alpine linux/debian linux/ubuntu; do
  installers="$(render "{{ index ._definitions.platforms \"$platform\" \"installers\" | join \" \" }}")"
  check "$platform: installers in sort order" "$installers" \
    "$(tr ' ' '\n' <<<"$installers" | LC_ALL=C sort | tr '\n' ' ' | sed 's/ $//')"
  check "$platform: system installer, mise, zinit" "mise zinit" "$(cut -d' ' -f2- <<<"$installers")"
done
check "the scripts sort: apk, apt, brew, then mise" \
  "run_onchange_after_dependencies-apk.sh.tmpl|run_onchange_after_dependencies-apt.sh.tmpl|run_onchange_after_dependencies-brew.sh.tmpl|run_onchange_after_dependencies-mise.sh.tmpl|" \
  "$(cd "$EXP_SRC/.chezmoiscripts" && printf '%s\n' run_onchange_after_dependencies-* | LC_ALL=C sort | tr '\n' '|')"

log ""
log "-- enabled per layer combination: every variant but docker/none"
## enabled <platform> <name> <variant> - tools/mise and tools/neovim enabled for the combination
enabled() {
  render '{{ range list "tools/mise" "tools/neovim" }}{{ includeTemplate "cdata/featureFlags/helpers/isEnabled" (dict "context" $ "flag" .) }} {{ end }}' \
    --override-data "$(profile_override "$1" "$2" "$3")"
}
for combination in "darwin machine minimal" "darwin machine lite" "darwin machine full" \
  "linux/ubuntu machine minimal" "linux/ubuntu machine lite" "linux/ubuntu machine full" \
  "linux/ubuntu actions lite" "linux/ubuntu actions full"; do
  # shellcheck disable=SC2086 # split into the three arguments
  check "$combination: both" "true true " "$(enabled $combination)"
done
for platform in linux/alpine linux/debian linux/ubuntu; do
  for variant in minimal lite full; do
    check "$platform docker/$variant: both" "true true " "$(enabled "$platform" docker "$variant")"
  done
  check "$platform docker/none: none" "false false " "$(enabled "$platform" docker none)"
done

log ""
log "-- install method: true picks the first installer of the platform the flag supports"
## method_on <flag> <platform> <name> <variant> [extra json under _overrides] - the method
method_on() {
  method "$1" --override-data "$(profile_override "$2" "$3" "$4")"
}
check "darwin: tools/mise brew" '"brew"' "$(method_on tools/mise darwin machine full)"
check "darwin: tools/neovim brew" '"brew"' "$(method_on tools/neovim darwin machine full)"
for platform in linux/ubuntu linux/debian; do
  check "$platform: tools/mise apt" '"apt"' "$(method_on tools/mise "$platform" docker lite)"
  check "$platform: tools/neovim apt" '"apt"' "$(method_on tools/neovim "$platform" docker lite)"
done
check "linux/alpine: tools/mise apk" '"apk"' "$(method_on tools/mise linux/alpine docker lite)"
check "linux/alpine: tools/neovim apk" '"apk"' "$(method_on tools/neovim linux/alpine docker lite)"
check "disabled: empty" '""' "$(method_on tools/neovim linux/alpine docker none)"
mise_first='{"_definitions":{"platforms":{"linux/debian":{"installers":["mise","apt","zinit"]}}},"_overrides":{"settings":{"platform":"linux/debian","profile":{"name":"docker","variant":"lite"}}}}'
check "true follows the platform order: mise first picks mise for tools/neovim" '"mise"' \
  "$(method tools/neovim --override-data "$mise_first")"
check "true skips an installer the flag does not support: tools/mise has no mise, picks apt" '"apt"' \
  "$(method tools/mise --override-data "$mise_first")"
check "true skips a method excluded on the platform: mise first on alpine, tools/neovim picks apk" '"apk"' \
  "$(method tools/neovim --override-data '{"_definitions":{"platforms":{"linux/alpine":{"installers":["mise","apk","zinit"]}}}}')"
## nvim_mise: tools/neovim with the mise method, on debian (mise is excluded for it on alpine)
nvim_mise='{"_overrides":{"settings":{"platform":"linux/debian","profile":{"name":"docker","variant":"lite"}},"featureFlags":{"tools/neovim":{"value":"mise"}}}}'
check "a string names the method: tools/neovim mise (debian)" '"mise"' "$(method tools/neovim --override-data "$nvim_mise")"
for platform in "darwin machine full" "linux/ubuntu docker lite"; do
  # shellcheck disable=SC2086 # split into the three arguments
  over="$(printf '{"_overrides":{"settings":{"platform":"%s","profile":{"name":"%s","variant":"%s"}},"featureFlags":{"tools/neovim":{"value":"mise"}}}}' $platform)"
  check "tools/neovim mise on ${platform%% *}" '"mise"' "$(method tools/neovim --override-data "$over")"
done
check "a string names the method: apk" '"apk"' \
  "$(method tools/neovim --override-data "$(flag_override tools/neovim '{"value":"apk"}')")"
check "helpers/getObj keeps the value as written (true)" "true" \
  "$(render '{{ (includeTemplate "cdata/featureFlags/helpers/getObj" (dict "context" . "flag" "tools/neovim") | fromJson).value }}')"

log ""
log "-- install method: failures"
check_fails "a method the flag does not support (not in spec.value.choices)" \
  'feature flag "tools/neovim" (_overrides.featureFlags.tools/neovim): value must be off (false, 0 or ""), true (the first installer of the platform that the flag supports) or one of "apk", "apt", "brew", "mise" (_definitions.featureFlags.tools/neovim.spec.value.choices), got "pip"' \
  '{{ includeTemplate "cdata/featureFlags/helpers/validate" (dict "context" .) }}' \
  --override-data "$(flag_override tools/neovim '{"value":"pip"}')"
check_fails "a method the flag does not support, in an inactive layer" \
  'feature flag "tools/mise" (_dynamic.darwin.machine.featureFlags.tools/mise): value must be off' \
  '{{ includeTemplate "cdata/featureFlags/helpers/validate" (dict "context" .) }}' \
  --override-data '{"_dynamic":{"darwin":{"machine":{"featureFlags":{"tools/mise":{"value":"mise"}}}}}}'
check_fails "a method not available on the platform: brew on alpine" \
  'feature flag "tools/neovim": install method "brew" is not an installer of platform "linux/alpine" (apk, mise, zinit); use true or one of those that the flag supports (apk, apt, brew, mise)' \
  "$(cat "$EXP_SRC/dot_local/share/kdf/dependencies-apk.txt.tmpl")" \
  --override-data "$(flag_override tools/neovim '{"value":"brew"}')"
check_fails "a method not available on the platform: apt on darwin" \
  'install method "apt" is not an installer of platform "darwin" (brew, mise, zinit)' \
  "$(cat "$EXP_SRC/dot_local/share/kdf/dependencies-brew.Brewfile.tmpl")" \
  --override-data '{"_overrides":{"settings":{"platform":"darwin","profile":{"name":"machine","variant":"full"}},"featureFlags":{"tools/neovim":{"value":"apt"}}}}'
check_fails "true with no installer of the platform the flag supports" \
  'feature flag "tools/neovim": value true picks the first installer of platform "linux/alpine" (zinit) that the flag supports (apk, apt, brew, mise), and there is none' \
  '{{ includeTemplate "cdata/dependencies/helpers/getMethod" (dict "context" . "flag" "tools/neovim") }}' \
  --override-data '{"_definitions":{"platforms":{"linux/alpine":{"installers":["zinit"]}}}}'
check_fails "method mise without tools/mise" \
  'feature flag "tools/neovim" is enabled with install method "mise", which requires "tools/mise", which is disabled' \
  "$(cat "$EXP_SRC/dot_local/share/kdf/dependencies-mise.toml.tmpl")" \
  --override-data '{"_overrides":{"settings":{"platform":"linux/debian","profile":{"name":"docker","variant":"lite"}},"featureFlags":{"tools/mise":{"value":false},"tools/neovim":{"value":"mise"}}}}'
check_fails "method mise without tools/mise: the apt state file fails too" \
  'which requires "tools/mise", which is disabled' \
  "$(cat "$EXP_SRC/dot_local/share/kdf/dependencies-apt.txt.tmpl")" \
  --override-data '{"_overrides":{"settings":{"platform":"linux/debian","profile":{"name":"docker","variant":"lite"}},"featureFlags":{"tools/mise":{"value":false},"tools/neovim":{"value":"mise"}}}}'
check_fails "tools/neovim mise on alpine: excluded, with the platform and the reason" \
  'feature flag "tools/neovim": install method "mise" does not work on platform "linux/alpine": mise has no musl build of neovim' \
  "$(cat "$EXP_SRC/dot_local/share/kdf/dependencies-apk.txt.tmpl")" \
  --override-data "$(flag_override tools/neovim '{"value":"mise"}')"
## excludePlatforms / excludeReason: checked by helpers/validate for every install flag, enabled or not
## (tools/ex stays off); ex_def <apk data json> - --override-data that defines tools/ex with it
ex_def() {
  printf '{"_definitions":{"featureFlags":{"tools/ex":{"description":"x","spec":{"value":{"type":"str","default":false,"choices":{"brew":"x","apk":%s}}}}}}}' "$1"
}
ex_where='feature flag "tools/ex" (_definitions.featureFlags.tools/ex.spec.value.choices.apk)'
validate_all='{{ includeTemplate "cdata/featureFlags/helpers/validate" (dict "context" .) }}'
check "valid keys on a disabled flag: validate passes" "" \
  "$(render "$validate_all" --override-data "$(ex_def '{"name":"x","excludePlatforms":["linux/alpine","darwin"],"excludeReason":"why"}')")"
## ex_fails <name> <expected message part> <apk data json>
ex_fails() {
  check_fails "$1" "$ex_where: $2" "$validate_all" --override-data "$(ex_def "$3")"
}
ex_fails "a platform that is not a key of _definitions.platforms" \
  'excludePlatforms has "alpine", which is not a platform (known: darwin, linux/alpine, linux/debian, linux/ubuntu)' \
  '{"name":"x","excludePlatforms":["alpine"],"excludeReason":"why"}'
ex_fails "an unknown platform after a known one" 'excludePlatforms has "linux/arch", which is not a platform' \
  '{"name":"x","excludePlatforms":["linux/alpine","linux/arch"],"excludeReason":"why"}'
ex_fails "excludePlatforms not a list" 'excludePlatforms must be a list of platform names, got "linux/alpine"' \
  '{"name":"x","excludePlatforms":"linux/alpine","excludeReason":"why"}'
ex_fails "excludePlatforms empty" 'excludePlatforms must list at least one platform (an empty list is malformed; drop both keys instead)' \
  '{"name":"x","excludePlatforms":[],"excludeReason":"why"}'
ex_fails "excludePlatforms with a number" 'excludePlatforms must be a list of platform names (strings), got 1' \
  '{"name":"x","excludePlatforms":[1],"excludeReason":"why"}'
ex_fails "excludePlatforms with a boolean" 'excludePlatforms must be a list of platform names (strings), got true' \
  '{"name":"x","excludePlatforms":[true],"excludeReason":"why"}'
ex_fails "excludePlatforms without excludeReason" 'excludePlatforms needs excludeReason, a string that says why' \
  '{"name":"x","excludePlatforms":["linux/alpine"]}'
ex_fails "excludeReason without excludePlatforms" 'excludeReason needs excludePlatforms, the platforms it is about' \
  '{"name":"x","excludeReason":"why"}'
ex_fails "excludeReason empty" 'excludeReason must be a non-empty string that says why, got ""' \
  '{"name":"x","excludePlatforms":["linux/alpine"],"excludeReason":""}'
ex_fails "excludeReason not a string" 'excludeReason must be a non-empty string that says why, got 3' \
  '{"name":"x","excludePlatforms":["linux/alpine"],"excludeReason":3}'
ex_fails "excludeReason a list" 'excludeReason must be a non-empty string that says why, got ["a"]' \
  '{"name":"x","excludePlatforms":["linux/alpine"],"excludeReason":["a"]}'
check_fails "the real tools/neovim, wrong platform name, flag off: validate fails" \
  'feature flag "tools/neovim" (_definitions.featureFlags.tools/neovim.spec.value.choices.mise): excludePlatforms has "alpine", which is not a platform' \
  "$validate_all" \
  --override-data '{"_overrides":{"featureFlags":{"tools/neovim":{"value":false}}},"_definitions":{"featureFlags":{"tools/neovim":{"spec":{"value":{"choices":{"mise":{"excludePlatforms":["alpine"]}}}}}}}}'
check_fails "the same through helpers/getObj (resolve)" 'excludePlatforms has "alpine", which is not a platform' \
  '{{ includeTemplate "cdata/featureFlags/helpers/getObj" (dict "context" . "flag" "tools/neovim") }}' \
  --override-data '{"_definitions":{"featureFlags":{"tools/neovim":{"spec":{"value":{"choices":{"mise":{"excludePlatforms":["alpine"]}}}}}}}}'
check "on another namespace the keys are plain data (not checked)" "" \
  "$(render "$validate_all" --override-data '{"_definitions":{"featureFlags":{"test/ex":{"description":"x","spec":{"value":{"type":"str","default":false,"choices":{"a":{"excludePlatforms":["alpine"]}}}}}}}}')"
## an installer of the platform without an install script yet (zinit) installs nothing: fails
zinit_flag='"tools/zx":{"description":"x","spec":{"value":{"type":"str","default":false,"choices":{"zinit":"x"}}}}'
zinit_true="{\"_definitions\":{\"featureFlags\":{$zinit_flag}},\"_overrides\":{\"featureFlags\":{\"tools/zx\":{\"value\":true}}}}"
zinit_named="{\"_definitions\":{\"featureFlags\":{$zinit_flag}},\"_overrides\":{\"featureFlags\":{\"tools/zx\":{\"value\":\"zinit\"}}}}"
for case in "true|$zinit_true" "zinit|$zinit_named"; do
  check_fails "an installer without a script yet (value ${case%%|*})" \
    'feature flag "tools/zx": install method "zinit" has no install script yet (home/.chezmoiscripts/run_onchange_after_dependencies-zinit.sh.tmpl)' \
    '{{ includeTemplate "cdata/dependencies/helpers/getMethod" (dict "context" . "flag" "tools/zx") }}' --override-data "${case#*|}"
done
check "the installers with a script are the scripts there" "apk apt brew mise" \
  "$(cd "$EXP_SRC/.chezmoiscripts" && printf '%s\n' run_onchange_after_dependencies-*.sh.tmpl | sed 's/^run_onchange_after_dependencies-\(.*\)\.sh\.tmpl$/\1/' | LC_ALL=C sort | tr '\n' ' ' | sed 's/ $//')"
check "helpers/getMethod lists the same installers as having a script" "yes" \
  "$(grep -qF '$scripts := list "apk" "apt" "brew" "mise"' "$EXP_SRC/.chezmoitemplates/cdata/dependencies/helpers/getMethod" && echo yes || echo no)"
check "tools/mise off, tools/neovim apk: fine" '["apk"] neovim  # flag: tools/neovim|' \
  "$(used --override-data "$(flag_override tools/mise '{"value":false}')") $(lines_of apk --override-data "$(flag_override tools/mise '{"value":false}')")"
check_fails "an integer value" \
  'feature flag "tools/neovim" (_overrides.featureFlags.tools/neovim): value must be off (false, 0 or ""), true (the first installer of the platform that the flag supports) or string (_definitions.featureFlags.tools/neovim.spec.value.type str), got integer: 2' \
  '{{ includeTemplate "cdata/featureFlags/helpers/validate" (dict "context" .) }}' \
  --override-data "$(flag_override tools/neovim '{"value":2}')"
check_fails "method helper on a flag of another namespace" \
  'cdata/dependencies/helpers/getMethod: feature flag "shell/zsh" is not a tools/*, apps/* or packages/* flag' \
  '{{ includeTemplate "cdata/dependencies/helpers/getMethod" (dict "context" . "flag" "shell/zsh") }}'
check_fails "a platform without installers" \
  'platform "linux/alpine" has no installers: add _definitions.platforms.linux/alpine.installers' \
  '{{ includeTemplate "cdata/dependencies/internal/installers" (dict "context" .) }}' \
  --override-data '{"_definitions":{"platforms":{"linux/alpine":{"installers":[]}}}}'

log ""
log "-- true only for tools/*, apps/*, packages/*"
## a flag of another namespace with value choices, and an install flag without them
choice='"test/choice":{"description":"a choice","spec":{"value":{"type":"str","default":false,"choices":["one","two"]}}}'
## JSON built outside "$(...)": bash 3.2 brace-expands "{a,b}" there (lib.sh)
choice_true="{\"_definitions\":{\"featureFlags\":{$choice}},\"_overrides\":{\"featureFlags\":{\"test/choice\":{\"value\":true}}}}"
choice_two="{\"_definitions\":{\"featureFlags\":{$choice}},\"_overrides\":{\"featureFlags\":{\"test/choice\":{\"value\":\"two\"}}}}"
check_fails "true on a flag of another namespace with value choices" \
  'feature flag "test/choice" (_overrides.featureFlags.test/choice): value must be off (false, 0 or "") or string (_definitions.featureFlags.test/choice.spec.value.type str), got boolean: true; true picks an installer only for tools/*, apps/* and packages/* flags' \
  '{{ includeTemplate "cdata/featureFlags/helpers/validate" (dict "context" .) }}' \
  --override-data "$choice_true"
check "a string from its value choices still works there" '"two"' \
  "$(render '{{ includeTemplate "cdata/featureFlags/helpers/getVal" (dict "context" . "flag" "test/choice") }}' \
    --override-data "$choice_two")"
check "true on a bool flag (shell/zsh): enabled as before" "true" \
  "$(render '{{ includeTemplate "cdata/featureFlags/helpers/isEnabled" (dict "context" . "flag" "shell/zsh") }}')"
for value in '"type":"bool","default":false' '"type":"str","default":false' \
  '"type":"str","default":false,"choices":["brew","apk"]' '"type":"int","default":0,"choices":[1]'; do
  check_fails "an install flag needs type str and map choices ($value)" \
    'feature flag "tools/plain" (_definitions.featureFlags.tools/plain.spec.value): a tools/*, apps/* or packages/* flag needs type str and choices, a map from each install method to its package' \
    '{{ includeTemplate "cdata/featureFlags/helpers/validate" (dict "context" .) }}' \
    --override-data "{\"_definitions\":{\"featureFlags\":{\"tools/plain\":{\"description\":\"x\",\"spec\":{\"value\":{$value}}}}}}"
done
for namespace in apps packages; do
  install_true="{\"_definitions\":{\"featureFlags\":{\"$namespace/x\":{\"description\":\"x\",\"spec\":{\"value\":{\"type\":\"str\",\"default\":true,\"choices\":{\"brew\":\"x\",\"apk\":\"x\"}}}}}}}"
  check "true on an $namespace/* flag: picks the installer" '"apk"' \
    "$(render "{{ includeTemplate \"cdata/dependencies/helpers/getMethod\" (dict \"context\" . \"flag\" \"$namespace/x\") }}" \
      --override-data "$install_true")"
done

log ""
log "-- package data"
## data_fails <name> <expected> <json of spec.value.choices.apk of tools/neovim>
data_fails() {
  check_fails "$1" "$2" "$(cat "$EXP_SRC/dot_local/share/kdf/dependencies-apk.txt.tmpl")" \
    --override-data "{\"_definitions\":{\"featureFlags\":{\"tools/neovim\":{\"spec\":{\"value\":{\"choices\":{\"apk\":$3}}}}}}}"
}
data_where='feature flag "tools/neovim" (_definitions.featureFlags.tools/neovim.spec.value.choices.apk)'
check "a map with name" 'mise    # flag: tools/mise|nvim-x  # flag: tools/neovim|' \
  "$(lines_of apk --override-data '{"_definitions":{"featureFlags":{"tools/neovim":{"spec":{"value":{"choices":{"apk":{"name":"nvim-x"}}}}}}}}')"
data_fails "a name with a space" "$data_where: the package must be a name of letters, digits and" '"neo vim"'
data_fails "a name with a quote" "$data_where: the package must be a name" "\"it's\""
data_fails "a map with an empty name" "$data_where: the package must be a name" '{"name":""}'
data_fails "a map with a number as name" "$data_where: the package must be a name" '{"name":1}'
data_fails "an empty map" "$data_where: the package must be a name" '{}'
data_fails "extrepo outside apt" "$data_where: unknown key \"extrepo\" (allowed: name, excludePlatforms, excludeReason)" '{"name":"neovim","extrepo":"x"}'
check_fails "extrepo with a bad name" \
  'feature flag "tools/mise" (_definitions.featureFlags.tools/mise.spec.value.choices.apt): extrepo must be an extrepo repository name' \
  "$(cat "$EXP_SRC/dot_local/share/kdf/dependencies-apt.txt.tmpl")" \
  --override-data '{"_overrides":{"settings":{"platform":"linux/debian","profile":{"name":"docker","variant":"lite"}}},"_definitions":{"featureFlags":{"tools/mise":{"spec":{"value":{"choices":{"apt":{"name":"mise","extrepo":"a b"}}}}}}}}'

log ""
log "-- state files per platform"
## the comments align: padded to the longest package of the file
mise_l='mise    # flag: tools/mise'
nvim_l='neovim  # flag: tools/neovim'
check "linux/alpine: apk lists mise, then neovim" "$mise_l|$nvim_l|" "$(state_lines apk)"
check "linux/alpine: installers in use" '["apk"]' "$(used)"
for installer in apt brew mise; do
  check "linux/alpine: no $installer lines" "" "$(lines_of "$installer")"
done
for platform in linux/debian linux/ubuntu; do
  over="$(profile_override "$platform" docker lite)"
  check "$platform: apt lists mise (extrepo), then neovim" "$mise_l (extrepo: mise)|$nvim_l|" "$(state_lines apt --override-data "$over")"
  check "$platform: installers in use" '["apt"]' "$(used --override-data "$over")"
  check "$platform: no apk, brew, mise lines" "" \
    "$(lines_of apk --override-data "$over")$(lines_of brew --override-data "$over")$(lines_of mise --override-data "$over")"
done
over="$(profile_override darwin machine full)"
check "darwin: Brewfile lists mise, then neovim" 'brew "mise"    # flag: tools/mise|brew "neovim"  # flag: tools/neovim|' \
  "$(state_lines brew --override-data "$over")"
check "darwin: installers in use" '["brew"]' "$(used --override-data "$over")"
check "darwin: no apk, apt, mise lines" "" \
  "$(lines_of apk --override-data "$over")$(lines_of apt --override-data "$over")$(lines_of mise --override-data "$over")"
for platform in linux/alpine linux/debian linux/ubuntu; do
  check "$platform docker/none: no installer in use" '[]' "$(used --override-data "$(profile_override "$platform" docker none)")"
done
check "tools/neovim mise: mise.toml" '[tools]|## flag: tools/neovim|"neovim" = "latest"|' \
  "$(state mise --override-data "$nvim_mise" | sed -n '/^\[tools\]$/,$p' | tr '\n' '|')"
check "tools/neovim mise: apt keeps mise only (alone: two spaces)" "mise  # flag: tools/mise (extrepo: mise)|" "$(state_lines apt --override-data "$nvim_mise")"
check "tools/neovim mise: installers in use, in platform order" '["apt","mise"]' "$(used --override-data "$nvim_mise")"
check "tools/neovim mise first in the platform: still listed after apt" '["mise","apt"]' \
  "$(used --override-data "$mise_first")"
rendered_state="$(state apk)"
check "header first" "## ~/.local/share/kdf/dependencies-apk.txt: apk packages of the enabled tools/* flags." \
  "$(head -n 1 <<<"$rendered_state")"
check "no template text left" "0" "$(grep -c -e '{{' -e '<no value>' <<<"$rendered_state")"
check "ends with one newline" "mN" "$(state apk | tail -c 2 | tr '\n' N)"
for installer in apk apt brew mise; do
  file="$(cd "$EXP_SRC/dot_local/share/kdf" && ls "dependencies-$installer".*.tmpl)"
  check "state file of $installer: ## header, data from cdata/dependencies/helpers/$(render_helper "$installer")" "yes yes" \
    "$(head -n 1 "$EXP_SRC/dot_local/share/kdf/$file" | grep -q "^## ~/.local/share/kdf/${file%.tmpl}: " && echo yes || echo no) $(grep -qF "includeTemplate \"cdata/dependencies/helpers/$(render_helper "$installer")\"" "$EXP_SRC/dot_local/share/kdf/$file" && echo yes || echo no)"
done

log ""
log "-- scripts"
rendered="$(script apk)"
check "apk: starts with the shebang" "#!/usr/bin/env bash" "$(head -n 1 <<<"$rendered")"
check "apk: bash -n" "status=0" "$(bash -n <<<"$rendered" 2>&1 && echo status=0)"
check "apk: no template text left" "0" "$(grep -c -e '{{' -e '<no value>' <<<"$rendered")"
check "apk: the packages of the state file" "packages=('mise' 'neovim')" "$(grep '^packages=' <<<"$rendered")"
check "apk: hash is the sha256sum of the state lines" "$(sha_lines apk)" "$(hash_of "$rendered")"
check "apk: hash changes with the list" "yes" \
  "$(h="$(hash_of "$(script apk --override-data "$(flag_override tools/mise '{"value":false}')")")"; [ -n "$h" ] && [ "$h" != "$(hash_of "$rendered")" ] && echo yes || echo no)"
check "apk: hash stays for an unrelated change" "$(hash_of "$rendered")" \
  "$(hash_of "$(script apk --override-data "$(flag_override shell/zsh '{"settings":{"keymap":"vi"}}')")")"
for installer in apt brew mise; do
  check "linux/alpine: $installer script renders empty (0 bytes)" "0" "$(script "$installer" | wc -c | tr -d ' ')"
  ## abortEmpty: no header either, so chezmoi writes no file (and removes one an earlier apply wrote)
  check "linux/alpine: $installer state file renders empty (0 bytes, abortEmpty)" "0" "$(state "$installer" | wc -c | tr -d ' ')"
done
check "the templates of the state files and scripts call abortEmpty, .chezmoiignore has no install entry" "8 0" \
  "$(grep -l 'abortEmpty' "$EXP_SRC"/dot_local/share/kdf/dependencies-*.tmpl "$EXP_SRC"/.chezmoiscripts/run_onchange_after_dependencies-*.tmpl | wc -l | tr -d ' ') $(grep -c '^\.[a-z].*dependencies-' "$EXP_SRC/.chezmoiignore")"
over="$(profile_override linux/debian docker lite)"
rendered="$(script apt --override-data "$over")"
check "apt: bash -n" "status=0" "$(bash -n <<<"$rendered" 2>&1 && echo status=0)"
check "apt: packages and extrepo repositories" "packages=('mise' 'neovim')|repos=('mise')|" \
  "$(grep -e '^packages=' -e '^repos=' <<<"$rendered" | tr '\n' '|')"
check "apt: hash is the sha256sum of the state lines" "$(sha_lines apt --override-data "$over")" "$(hash_of "$rendered")"
check "apt without extrepo: empty repos" "repos=()" \
  "$(grep '^repos=' <<<"$(script apt --override-data '{"_overrides":{"settings":{"platform":"linux/debian","profile":{"name":"docker","variant":"lite"}},"featureFlags":{"tools/mise":{"value":false}}}}')")"
over="$(profile_override darwin machine full)"
rendered="$(script brew --override-data "$over")"
check "brew: bash -n" "status=0" "$(bash -n <<<"$rendered" 2>&1 && echo status=0)"
## chezmoi cleans the path: a TMPDIR ending in / (macOS) gives a // in $EXP_DIR
check "brew: brew bundle on the state file, no upgrade" \
  "brewfile='$(printf '%s' "$EXP_DIR" | tr -s /)/dst/.local/share/kdf/dependencies-brew.Brewfile'|\"\$brew\" bundle install --no-upgrade --file=\"\$brewfile\"|" \
  "$(grep -e '^brewfile=' -e '^"$brew" bundle install' <<<"$rendered" | tr '\n' '|')"
check "brew: hash is the sha256sum of the state lines" "$(sha_lines brew --override-data "$over")" "$(hash_of "$rendered")"
rendered="$(script mise --override-data "$nvim_mise")"
check "mise: bash -n" "status=0" "$(bash -n <<<"$rendered" 2>&1 && echo status=0)"
check "mise: one mise use per tool" "tools=('neovim@latest')" "$(grep '^tools=' <<<"$rendered")"
check "mise: looks on PATH, then in the brew prefixes and ~/.local/bin" \
  "for candidate in '/opt/homebrew/bin/mise' '/usr/local/bin/mise' '/home/linuxbrew/.linuxbrew/bin/mise' \"\$HOME\"/'.local/bin/mise'; do" \
  "$(grep '^for candidate in ' <<<"$rendered")"
## run_mise_script <PATH> <rendered script> - run it with a temp HOME and PATH; its output and status
mhome="$EXP_DIR/mhome"
mkdir -p "$mhome/.local/bin"
printf '#!/bin/sh\necho "fake mise $*"\n' >"$mhome/.local/bin/mise" && chmod +x "$mhome/.local/bin/mise"
run_mise_script() {
  local status=0 out
  out="$(env HOME="$mhome" PATH="$1" /bin/bash -c "$2" 2>&1)" || status=$?
  printf '%s|status=%s' "$(tr '\n' '|' <<<"$out" | sed 's/|$//')" "$status"
}
check "mise: not on PATH, found in ~/.local/bin; logs each step" "[kdf dependencies-mise] mise: $mhome/.local/bin/mise|[kdf dependencies-mise] mise use --global neovim@latest|fake mise use --global --yes neovim@latest|[kdf dependencies-mise] done|status=0" \
  "$(run_mise_script "$EXP_DIR/nobin" "$rendered")"
mv "$mhome/.local/bin/mise" "$mhome/mise.off"
check "mise: nowhere: fails with a message" "[kdf dependencies-mise] mise is not installed (feature flag tools/mise installs it)|status=1" \
  "$(run_mise_script "$EXP_DIR/nobin" "$rendered")"
check "kdf-verify mise checks look in the same places" "yes yes" \
  "$(for f in mise neovim; do grep -qF 'includeTemplate "cdata/dependencies/helpers/getLocations" (dict "command" "mise")' "$EXP_SRC/.featureFlags/tools/$f/_verify.tmpl" && printf 'yes ' || printf 'no '; done | sed 's/ $//')"
check_fails "locations: an unknown command" 'cdata/dependencies/helpers/getLocations: no known locations for command "brew"' \
  '{{ includeTemplate "cdata/dependencies/helpers/getLocations" (dict "command" "brew") }}'
## the XDG directories of `mise use --global`: those ~/.zshrc exports (shell/zsh general-env), so
## the shell's mise reads the config and the installs the script wrote, whatever the caller's are
zsh_xdg="$(grep -E '^export XDG_(CONFIG|DATA|CACHE)_HOME=' "$EXP_SRC/.featureFlags/shell/zsh/general-env.tmpl" | sed 's/^export //' | tr '\n' ' ')"
check "mise: the XDG directories of ~/.zshrc for mise use" "${zsh_xdg}\\" \
  "$(grep -oE '^  XDG_CONFIG_HOME=.*$' <<<"$rendered" | sed 's/^  //' | tr -s ' ')"
## nvim_mise_run of the tools/neovim checks of kdf-verify.sh: the same XDG directories
check "kdf-verify nvim_mise_run: the XDG directories of ~/.zshrc" "$zsh_xdg" \
  "$(sed -n '/^nvim_mise_run() {$/,/^}$/p' "$EXP_SRC/.featureFlags/tools/neovim/_verify.tmpl" | grep -oE 'XDG_[A-Z]+_HOME="[^"]*"' | tr '\n' ' ')"
check "mise: hash is the sha256sum of the state lines" "$(sha_lines mise --override-data "$nvim_mise")" "$(hash_of "$rendered")"
for platform in linux/alpine linux/debian linux/ubuntu; do
  for installer in apk apt mise; do
    check "$platform docker/none: $installer script renders empty" "0" \
      "$(script "$installer" --override-data "$(profile_override "$platform" docker none)" | wc -c | tr -d ' ')"
  done
done

log ""
if [ ! -e "$MARKER" ]; then
  log "-- apply path: skipped, $MARKER is missing (run this in the sandbox)"
  finish
fi

log "-- apply path ($MARKER exists)"
init_detected >/dev/null
platform="$(render '{{ includeTemplate "cdata/settings/helpers/getPlatform" (dict "context" .) }}')"
system="$(render '{{ index (includeTemplate "cdata/dependencies/internal/installers" (dict "context" .) | fromJson) 0 }}')"
ext="txt"
[ "$system" = "brew" ] && ext="Brewfile"
state_file="$EXP_DIR/dst/.local/share/kdf/dependencies-$system.$ext"
## managed_kdf [chezmoi args...] - the dependencies state files and scripts that render non-empty
## (the others call abortEmpty: `managed` still lists them, but chezmoi writes or runs nothing),
## each followed by "|"
managed_kdf() {
  local target installer
  run managed --include files,scripts "$@" | grep -e 'kdf/dependencies-' -e 'chezmoiscripts/dependencies-' |
    while read -r target; do
      if [[ "$target" == .chezmoiscripts/* ]]; then
        installer="${target#.chezmoiscripts/dependencies-}"
        script "${installer%.sh}" "$@"
      else
        cz cat "$@" "$EXP_DIR/dst/$target"
      fi | grep -q . && printf '%s|' "$target"
    done
}
check "$platform: the state file and script of $system only" \
  ".chezmoiscripts/dependencies-$system.sh|.local/share/kdf/dependencies-$system.$ext|" "$(managed_kdf)"
run apply --force >/dev/null
check "apply writes the state file, equal to a fresh render" "same" \
  "$(state "$system" | cmp -s - "$state_file" && echo same || echo different)"
check "mise and nvim are on PATH after the apply" "yes yes" \
  "$(command -v mise >/dev/null && echo yes || echo no) $(command -v nvim >/dev/null && echo yes || echo no)"
check "nvim --version" "status=0" "$(nvim --version >/dev/null 2>&1 && echo status=0 || echo status=$?)"
check "diff after the apply: empty" "" "$(run diff --no-pager)"
nvim_off="$(flag_override tools/neovim '{"value":false}')"
diff_out="$(run diff --no-pager --exclude=scripts --override-data "$nvim_off")"
## the comments align, so the mise line loses the padding of the longer neovim line
check "diff when tools/neovim goes off: its line removed, mise re-padded" "yes" \
  "$(grep -q -- '^-.*# flag: tools/neovim$' <<<"$diff_out" && grep -qE -- '^\+(brew )?"?mise"?  # flag: tools/mise' <<<"$diff_out" && echo yes || echo no)"
both_off='{"_overrides":{"featureFlags":{"tools/mise":{"value":false},"tools/neovim":{"value":false}}}}'
check "both off: no state file and no script rendered" "" "$(managed_kdf --override-data "$both_off")"
run apply --force --override-data "$both_off" >/dev/null
check "both off: apply removes the state file (abortEmpty)" "no" "$([ -e "$state_file" ] && echo yes || echo no)"
run apply --force >/dev/null
check "back on: apply writes the state file again" "yes" "$([ -s "$state_file" ] && echo yes || echo no)"
check_status() {
  local status=0
  run "$@" >/dev/null 2>&1 || status=$?
  printf 'status=%s' "$status"
}
mise_on="$(flag_override tools/neovim '{"value":"mise"}')"
if [ "$platform" = "linux/alpine" ]; then
  check "alpine: tools/neovim mise fails status (excluded)" "status=1" "$(check_status status --override-data "$mise_on")"
else
  log ""
  log "-- apply path: tools/neovim with the mise method ($platform)"
  managed_mise="$(managed_kdf --override-data "$mise_on")"
  check "tools/neovim mise: the mise state file and script are rendered too" "yes yes" \
    "$([[ "$managed_mise" == *".chezmoiscripts/dependencies-mise.sh|"* ]] && echo yes || echo no) $([[ "$managed_mise" == *".local/share/kdf/dependencies-mise.toml|"* ]] && echo yes || echo no)"
  run apply --force --override-data "$mise_on" >/dev/null
  ## the scripts ran with the HOME of cz ($EXP_DIR/home): put the applied files and the config there
  ## and run the kdf-verify.sh this apply wrote (rendered with the mise method)
  ahome="$EXP_DIR/home"
  cp -R "$EXP_DIR/dst/." "$ahome/"
  mkdir -p "$ahome/.config/chezmoi" && cp "$EXP_CFG" "$ahome/.config/chezmoi/chezmoi.yaml"
  ## what made CI fail: the caller's environment and directory. The GitHub runner sets
  ## XDG_CONFIG_HOME (another global mise config than the one of $ahome), and a project config
  ## that pins another neovim (here one that is not installed) makes the global one inactive.
  ## kdf-verify.sh and the checks below run from such a project with such an environment and must
  ## still see the global mise config of $ahome (they start mise from /, with env -i or without
  ## the XDG variables).
  pdir="$EXP_DIR/project"
  mkdir -p "$pdir" "$EXP_DIR/other-config" && printf '[tools]\nneovim = "0.9.0"\n' >"$pdir/mise.toml"
  here="$PWD"
  cd "$pdir" || exit 1
  export MISE_TRUSTED_CONFIG_PATHS="$pdir"
  check "tools/neovim mise: the project config hides the global neovim here" "no" \
    "$(env HOME="$ahome" mise which nvim >/dev/null 2>&1 && echo yes || echo no)"
  check "tools/neovim mise: another XDG_CONFIG_HOME hides it too" "no" \
    "$(cd / && env HOME="$ahome" XDG_CONFIG_HOME="$EXP_DIR/other-config" mise which nvim >/dev/null 2>&1 && echo yes || echo no)"
  xdg_was="${XDG_CONFIG_HOME-unset}"
  export XDG_CONFIG_HOME="$EXP_DIR/other-config"
  status=0
  vout="$(env -u XDG_CONFIG_HOME -u XDG_DATA_HOME -u XDG_CACHE_HOME -u XDG_STATE_HOME \
    -u KDF_VERIFY_EXPECT_PLATFORM -u KDF_VERIFY_EXPECT_PROFILE_NAME -u KDF_VERIFY_EXPECT_PROFILE_VARIANT \
    HOME="$ahome" "$ahome/.local/bin/kdf-verify.sh" 2>&1)" || status=$?
  check "tools/neovim mise: kdf-verify.sh passes" "status=0" "status=$status"
  check "tools/neovim mise: nvim through mise" "yes yes" \
    "$(grep -qxF '  PASS  nvim (mise which nvim)' <<<"$vout" && echo yes || echo no) $(grep -qxF '  PASS  ~/.local/share/kdf/dependencies-mise.toml lists tools/neovim' <<<"$vout" && echo yes || echo no)"
  check "tools/neovim mise: kdf-verify.sh checks mise in zsh" "yes yes" \
    "$(grep -qxF '  PASS  mise is active (tools/mise)' <<<"$vout" && echo yes || echo no) $(grep -qxF '  PASS  interactive zsh: nvim is the one of mise' <<<"$vout" && echo yes || echo no)"
  ## ~/.zshrc activates mise (shell/zsh tools-mise.tmpl): an interactive zsh finds the nvim of mise
  ## first, although the apply above also installed nvim with the system installer
  status=0
  zout="$(cd / && env -i HOME="$ahome" PATH="$PATH" TERM=dumb zsh -i -c 'command -v nvim && nvim --version' </dev/null 2>&1)" || status=$?
  check "tools/neovim mise: zsh -i finds nvim, nvim --version runs" "status=0" "status=$status"
  ## the reference from the same directory and environment as zsh -i: the global mise config only
  check "tools/neovim mise: that nvim is the one mise installed" \
    "$(cd / && env -i HOME="$ahome" PATH="$PATH" mise which nvim 2>&1)" "$(head -n 1 <<<"$zout")"
  check "tools/neovim mise: nvim --version prints NVIM" "yes" "$(sed -n 2p <<<"$zout" | grep -q '^NVIM v' && echo yes || echo no)"
  unset MISE_TRUSTED_CONFIG_PATHS XDG_CONFIG_HOME
  [ "$xdg_was" = unset ] || export XDG_CONFIG_HOME="$xdg_was"
  cd "$here" || exit 1

  ## kdf-verify.sh run the way a user runs it: from an interactive zsh where mise is already
  ## active (its PATH has the mise shims and install directories)
  status=0
  # shellcheck disable=SC2016 # zsh expands it
  zvout="$(cd / && env -i HOME="$ahome" PATH="$PATH" TERM=dumb zsh -ic 'print -r -- "MISE_SHELL=$MISE_SHELL"; "$HOME/.local/bin/kdf-verify.sh"' </dev/null 2>&1)" || status=$?
  check "tools/neovim mise: kdf-verify.sh from an interactive zsh with mise active passes" \
    "MISE_SHELL=zsh status=0" "$(head -n 1 <<<"$zvout") status=$status"
  check "tools/neovim mise: there, nvim of a fresh interactive zsh is the one of mise" "yes" \
    "$(grep -qxF '  PASS  interactive zsh: nvim is the one of mise' <<<"$zvout" && echo yes || echo no)"

  log ""
  log "-- apply path: tools/neovim mise, applied with other XDG directories ($platform)"
  ## a fresh home and state, applied with XDG_* outside the home (a user who sets them, the CI
  ## runner): mise must still write ~/.config/mise and ~/.local/share/mise, where the shell looks
  xhome="$EXP_DIR/xdghome"
  xother="$EXP_DIR/xdg-other"
  mkdir -p "$xhome"
  status=0
  env HOME="$xhome" XDG_CONFIG_HOME="$xother/config" XDG_DATA_HOME="$xother/data" \
    XDG_CACHE_HOME="$xother/cache" XDG_STATE_HOME="$xother/state" "$EXP_BIN" --no-tty \
    --source "$EXP_SRC" --destination "$xhome" --config "$EXP_CFG" --cache "$EXP_DIR/xdg-cz-cache" \
    --persistent-state "$EXP_DIR/xdg-state.boltdb" apply --force --override-data "$mise_on" \
    </dev/null >/dev/null 2>&1 || status=$?
  check "other XDG: apply" "status=0" "status=$status"
  check "other XDG: neovim in ~/.config/mise/config.toml, nothing under the caller's XDG_CONFIG_HOME" "yes no" \
    "$(grep -q '^neovim = ' "$xhome/.config/mise/config.toml" 2>/dev/null && echo yes || echo no) $([ -e "$xother/config/mise" ] && echo yes || echo no)"
  check "other XDG: installed under ~/.local/share/mise" "yes" \
    "$([ -d "$xhome/.local/share/mise/installs/neovim" ] && echo yes || echo no)"
  status=0
  xout="$(cd / && env -i HOME="$xhome" PATH="$PATH" TERM=dumb zsh -i -c 'command -v nvim' </dev/null 2>&1)" || status=$?
  check "other XDG: zsh -i finds the nvim of mise" \
    "$xhome/.local/share/mise/installs/neovim/latest/bin/nvim status=0" "$xout status=$status"
fi
other_method='{"_overrides":{"featureFlags":{"tools/neovim":{"value":"brew"}}}}'
[ "$system" = brew ] && other_method='{"_overrides":{"featureFlags":{"tools/neovim":{"value":"apk"}}}}'
check "a method the platform does not have: status fails (the state file and script render)" "status=1" \
  "$(check_status status --override-data "$other_method")"

finish
