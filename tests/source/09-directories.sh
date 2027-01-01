#!/usr/bin/env bash

## config/directories, kamontat/directory, smartertravel/directory: the project folders
## (~/<root>/<name>) that home/.chezmoiscripts/run_onchange_after_directories.sh.tmpl creates, one
## `mkdir -p` per enabled group flag, and the checks of cdata/directories/helpers/getPath.
## Rendering (and running the rendered script on a temp HOME) works everywhere. The apply path
## needs the sandbox marker, so it runs only in the sandbox; on the host every target, scripts
## included, is ignored (01).

# shellcheck disable=SC2088 # "~/..." is a check name or a setting value, not a path
# shellcheck disable=SC2016 # template and shell text in single quotes is meant literally
# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "09 project directories"

use_source
use_config "linux/alpine" "docker" "lite"

script_tmpl="$EXP_SRC/.chezmoiscripts/run_onchange_after_directories.sh.tmpl"
## script [chezmoi args...] - render the real script template
script() {
  cz execute-template "$@" <"$script_tmpl"
}
## mkdirs <rendered script> - its create_folder lines, each followed by "|"
mkdirs() {
  grep '^create_folder ' <<<"$1" | tr '\n' '|'
}
## path_of <flag> [chezmoi args...] - the helper's JSON for the flag
path_of() {
  local flag="$1"
  shift
  render "{{ includeTemplate \"cdata/directories/helpers/getPath\" (dict \"context\" . \"flag\" \"$flag\") }}" "$@"
}
## path_fails <name> <expected message part> <flag> <override json>
path_fails() {
  check_fails "$1" "$2" "{{ includeTemplate \"cdata/directories/helpers/getPath\" (dict \"context\" . \"flag\" \"$3\") }}" \
    --override-data "$4"
}
## run_script <home> <rendered script> - run it with bash on a temp HOME; "status=<n>"
run_script() {
  local status=0
  env HOME="$1" bash -c "$2" >/dev/null 2>&1 || status=$?
  printf 'status=%s' "$status"
}
## tree <dir> - every path below it, sorted, each followed by "|"
tree() {
  (cd "$1" && find . -mindepth 1 | sort | tr '\n' '|')
}

kp="create_folder 'Projects/Personal'"
sp="create_folder 'Projects/Smartertravel'"

log ""
log "-- flags (definitions and layers)"
check "config/directories on by default (the definition)" "true" \
  "$(render '{{ index ._definitions.featureFlags "config/directories" "spec" "value" "default" }}')"
check "group flags off by default (the definitions)" "false false" \
  "$(render '{{ index ._definitions.featureFlags "kamontat/directory" "spec" "value" "default" }} {{ index ._definitions.featureFlags "smartertravel/directory" "spec" "value" "default" }}')"
check "group flags require config/directories" "[config/directories] [config/directories]" \
  "$(render '{{ index ._definitions.featureFlags "kamontat/directory" "requires" }} {{ index ._definitions.featureFlags "smartertravel/directory" "requires" }}')"
## enabled <platform> <name> <variant> - which of the three flags are enabled for the combination
enabled() {
  render '{{ range list "config/directories" "kamontat/directory" "smartertravel/directory" }}{{ includeTemplate "cdata/featureFlags/helpers/isEnabled" (dict "context" $ "flag" .) }} {{ end }}' \
    --override-data "$(profile_override "$1" "$2" "$3")"
}
check "darwin machine/full: all three" "true true true " "$(enabled darwin machine full)"
check "darwin machine/minimal: all three" "true true true " "$(enabled darwin machine minimal)"
check "darwin machine/lite: all three" "true true true " "$(enabled darwin machine lite)"
## linux: lite or higher gets both folders, minimal the personal one only
for platform in linux/alpine linux/debian linux/ubuntu; do
  for variant in lite full; do
    check "$platform docker/$variant: all three" "true true true " "$(enabled "$platform" docker "$variant")"
  done
  check "$platform docker/minimal: root and personal only" "true true false " "$(enabled "$platform" docker minimal)"
done
check "linux/ubuntu machine/minimal: root and personal only" "true true false " "$(enabled linux/ubuntu machine minimal)"
for combination in "linux/ubuntu machine lite" "linux/ubuntu machine full" "linux/ubuntu actions lite" \
  "linux/ubuntu actions full"; do
  # shellcheck disable=SC2086 # split into the three arguments
  check "$combination: all three" "true true true " "$(enabled $combination)"
done
for platform in linux/alpine linux/debian linux/ubuntu; do
  check "$platform docker/none: none" "false false false " "$(enabled "$platform" docker none)"
done


## from here on the config is docker/minimal (kamontat/directory only); a case turns other flags
## on or off with an override
use_config "linux/alpine" "docker" "minimal"

log ""
log "-- cdata/directories/helpers/getPath"
check "kamontat/directory" '{"path":"Projects/Personal","shortName":"ps"}' "$(path_of kamontat/directory)"
check "smartertravel/directory" '{"path":"Projects/Smartertravel","shortName":"st"}' "$(path_of smartertravel/directory)"
check "settings from a later layer" '{"path":"src/kc/home.v2_x-y","shortName":"me2"}' \
  "$(path_of kamontat/directory --override-data \
    '{"_overrides":{"featureFlags":{"config/directories":{"settings":{"root":"src/kc"}},"kamontat/directory":{"settings":{"name":"home.v2_x-y","shortName":"me2"}}}}}')"
root_e='feature flag "config/directories": setting "root" must be a folder relative to $HOME'
for root in /abs '~/x' '$HOME/x' 'a/../b' '..' '' Projects/ ./Projects a//b Projects/. a:b / 'a*' 'a?' 'a[b' 'a]b' 'a(b' 'a)b' 'a\\b' 'a\tb' \
  'a+b' 'a{b' 'a}b' 'a|b' 'a^b' 'a b' 'a`b' "it's" 'a#b' 'a!b' 'a;b' 'a&b' 'a,b' 'a=b' 'a@b' 'a%b' 'é'; do
  path_fails "root: \"$root\"" "$root_e: folder names of letters, digits, \`.\`, \`_\` and \`-\` joined by one \`/\` (no empty, \`.\` or \`..\` segment, no leading or trailing \`/\`); got \"$root\"" \
    kamontat/directory "$(flag_override config/directories "{\"settings\":{\"root\":\"$root\"}}")"
done
name_e='feature flag "kamontat/directory": setting "name" must be one folder name of letters, digits, `.`, `_` and `-` (not `.` or `..`)'
for name in a/b .. . '' 'a b' '~x' a:b 'a*' 'a?' 'a[b' 'a]b' 'a(b' 'a)b' 'a\\b' 'a+b' 'a{b' 'a}b' 'a|b' 'a^b' 'a`b' "it's" '$x'; do
  path_fails "name: \"$name\"" "$name_e; got \"$name\"" kamontat/directory \
    "$(flag_override kamontat/directory "{\"settings\":{\"name\":\"$name\"}}")"
done
short_e='feature flag "smartertravel/directory": setting "shortName" must be lowercase letters and digits'
for short in PS p-s '' 'p s'; do
  path_fails "shortName: \"$short\"" "$short_e; got \"$short\"" smartertravel/directory \
    "$(flag_override smartertravel/directory "{\"settings\":{\"shortName\":\"$short\"}}")"
done
path_fails "name: not a string" 'feature flag "kamontat/directory" (_overrides.featureFlags.kamontat/directory): setting "name" must be string (_definitions.featureFlags.kamontat/directory.spec.settings.name.type str)' \
  kamontat/directory "$(flag_override kamontat/directory '{"settings":{"name":1}}')"
path_fails "unknown setting" 'setting "folder" is not defined' \
  kamontat/directory "$(flag_override kamontat/directory '{"settings":{"folder":"x"}}')"

log ""
log "-- requires"
check_fails "config/directories off, kamontat/directory on: fails" \
  'feature flag "kamontat/directory" is enabled but requires "config/directories", which is disabled' \
  '{{ includeTemplate "cdata/featureFlags/helpers/isEnabled" (dict "context" . "flag" "kamontat/directory") }}' \
  --override-data "$(flag_override config/directories '{"value":false}')"
check_fails "config/directories off, smartertravel/directory on: the script fails" \
  'feature flag "smartertravel/directory" is enabled but requires "config/directories", which is disabled' \
  "$(cat "$script_tmpl")" \
  --override-data '{"_overrides":{"featureFlags":{"config/directories":{"value":false},"kamontat/directory":{"value":false},"smartertravel/directory":{"value":true}}}}'
check "config/directories off with both group flags off: nothing to do" "" \
  "$(script --override-data '{"_overrides":{"featureFlags":{"config/directories":{"value":false},"kamontat/directory":{"value":false}}}}')"
check "config/directories on alone: creates nothing" "" \
  "$(script --override-data "$(flag_override kamontat/directory '{"value":false}')")"

log ""
log "-- the script, rendered"
rendered="$(script)"
check "starts with the shebang" "#!/usr/bin/env bash" "$(head -n 1 <<<"$rendered")"
check "linux/alpine docker/minimal: one mkdir (kamontat)" "$kp|" "$(mkdirs "$rendered")"
check "bash -n" "status=0" "$(bash -n <<<"$rendered" 2>&1 && echo status=0)"
check "no template text left" "0" "$(grep -c -e '{{' -e '<no value>' <<<"$rendered")"
check "darwin machine/full: two mkdir" "$kp|$sp|" \
  "$(mkdirs "$(script --override-data "$(profile_override darwin machine full)")")"
check "smartertravel on from a later layer: two mkdir" "$kp|$sp|" \
  "$(mkdirs "$(script --override-data "$(flag_override smartertravel/directory '{"value":true}')")")"
check "smartertravel alone: one mkdir" "$sp|" \
  "$(mkdirs "$(script --override-data '{"_overrides":{"featureFlags":{"kamontat/directory":{"value":false},"smartertravel/directory":{"value":true}}}}')")"
for platform in linux/alpine linux/debian linux/ubuntu; do
  check "$platform docker/none: renders empty (0 bytes)" "0" \
    "$(script --override-data "$(profile_override "$platform" docker none)" | wc -c | tr -d ' ')"
done
rendered="$(script --override-data '{"_overrides":{"featureFlags":{"config/directories":{"settings":{"root":"src/kc.v2_x-y"}}}}}')"
check "root with every accepted punctuation, in single quotes" "create_folder 'src/kc.v2_x-y/Personal'|" "$(mkdirs "$rendered")"

log ""
log "-- the state file ~/.local/share/kdf/directories.txt and the script hash"
state_tmpl="$EXP_SRC/dot_local/share/kdf/directories.txt.tmpl"
## state [chezmoi args...] - render the real state file template
state() {
  cz execute-template "$@" <"$state_tmpl"
}
## state_lines [chezmoi args...] - the data lines of the state file (not the ## header), each followed by "|"
state_lines() {
  state "$@" | grep -v -e '^##' -e '^$' | tr '\n' '|'
}
## hash_of <rendered script> - its "## directories hash:" value
hash_of() {
  sed -n 's/^## directories hash: //p' <<<"$1"
}
## the comments align: padded to the longest folder of the file
kl='Projects/Personal  # flag: kamontat/directory'
kl2='Projects/Personal       # flag: kamontat/directory'
sl='Projects/Smartertravel  # flag: smartertravel/directory'
header='## ~/.local/share/kdf/directories.txt: folders of the enabled <group>/directory flags, below $HOME.'
rendered_state="$(state)"
check "header first" "$header" "$(head -n 1 <<<"$rendered_state")"
check "no template text left" "0" "$(grep -c -e '{{' -e '<no value>' <<<"$rendered_state")"
check "linux/alpine docker/minimal: Personal only" "$kl|" "$(state_lines)"
check "linux/alpine docker/lite: Personal, then Smartertravel (comments aligned)" "$kl2|$sl|" \
  "$(state_lines --override-data "$(profile_override linux/alpine docker lite)")"
check "darwin machine/full: Personal, then Smartertravel" "$kl2|$sl|" \
  "$(state_lines --override-data "$(profile_override darwin machine full)")"
for combination in "linux/ubuntu machine minimal" "linux/debian docker minimal"; do
  # shellcheck disable=SC2086 # split into the three arguments
  check "$combination: Personal only" "$kl|" "$(state_lines --override-data "$(profile_override $combination)")"
done
for platform in linux/alpine linux/debian linux/ubuntu; do
  check "$platform docker/none: the header only" \
    "$(sed -n '/^##/p' <<<"$rendered_state")" \
    "$(state --override-data "$(profile_override "$platform" docker none)")"
  check "$platform docker/none: one newline after the header" ".N" \
    "$(state --override-data "$(profile_override "$platform" docker none)" | tail -c 2 | tr '\n' N)"
done
check "order is fixed: smartertravel alone keeps its line" "$sl|" \
  "$(state_lines --override-data '{"_overrides":{"featureFlags":{"kamontat/directory":{"value":false},"smartertravel/directory":{"value":true}}}}')"
check "overrides change the lines" 'src/kc/home           # flag: kamontat/directory|src/kc/Smartertravel  # flag: smartertravel/directory|' \
  "$(state_lines --override-data '{"_overrides":{"featureFlags":{"config/directories":{"settings":{"root":"src/kc"}},"kamontat/directory":{"settings":{"name":"home"}},"smartertravel/directory":{"value":true}}}}')"
check "a bad setting fails the state file too" "yes" \
  "$(out="$(state --override-data "$(flag_override kamontat/directory '{"settings":{"name":"a/b"}}')" 2>&1)"; [[ "$out" == *'setting "name" must be one folder name'* ]] && echo yes || echo no)"
## the script and the state file come from the same helpers: one mkdir per state line, same order
check "script mkdir lines follow the state lines" \
  "$(state_lines --override-data "$(profile_override darwin machine full)" | tr '|' '\n' | sed -n "s/^\(.*[^ ]\)  *# flag: .*$/create_folder '\1'/p" | tr '\n' '|')" \
  "$(mkdirs "$(script --override-data "$(profile_override darwin machine full)")")"
script_lite="$(script)"
check "script hash: sha256sum of the state lines" \
  "$(state | grep -v -e '^##' -e '^$' | { sha256sum 2>/dev/null || shasum -a 256; } | cut -d' ' -f1)" \
  "$(hash_of "$script_lite")"
check "script hash: the same for the same list" "$(hash_of "$script_lite")" "$(hash_of "$(script)")"
check "script hash: the same when an unrelated setting changes" "$(hash_of "$script_lite")" \
  "$(hash_of "$(script --override-data "$(flag_override shell/zsh '{"settings":{"keymap":"vi"}}')")")"
check "script hash: the same when only shortName changes (not in the list)" "$(hash_of "$script_lite")" \
  "$(hash_of "$(script --override-data "$(flag_override kamontat/directory '{"settings":{"shortName":"me"}}')")")"
hash_st="$(hash_of "$(script --override-data "$(flag_override smartertravel/directory '{"value":true}')")")"
hash_name="$(hash_of "$(script --override-data "$(flag_override kamontat/directory '{"settings":{"name":"home"}}')")")"
check "script hash: changes with a flag" "yes" "$([ -n "$hash_st" ] && [ "$hash_st" != "$(hash_of "$script_lite")" ] && echo yes || echo no)"
check "script hash: changes with a folder name" "yes" \
  "$([ -n "$hash_name" ] && [ "$hash_name" != "$(hash_of "$script_lite")" ] && [ "$hash_name" != "$hash_st" ] && echo yes || echo no)"

log ""
log "-- the script, run with bash on a temp HOME"
shome="$EXP_DIR/shome"
mkdir -p "$shome"
both="$(script --override-data "$(profile_override darwin machine full)")"
check "creates both folders" "status=0 ./Projects|./Projects/Personal|./Projects/Smartertravel|" \
  "$(run_script "$shome" "$both") $(tree "$shome")"
check "runs again without an error" "status=0" "$(run_script "$shome" "$both")"
check "logs each folder: there already, then done" \
  "[kdf directories] exists: ~/Projects/Personal|[kdf directories] exists: ~/Projects/Smartertravel|[kdf directories] done|" \
  "$(env HOME="$shome" bash -c "$both" 2>&1 | tr '\n' '|')"
lhome="$EXP_DIR/lhome"
check "logs each folder it creates" \
  "[kdf directories] create: ~/Projects/Personal|[kdf directories] create: ~/Projects/Smartertravel|[kdf directories] done|" \
  "$(mkdir -p "$lhome" && env HOME="$lhome" bash -c "$both" 2>&1 | tr '\n' '|')"
touch "$shome/Projects/Smartertravel/keep"
check "only creates: a later run without smartertravel keeps its folder and files" \
  "status=0 ./Projects|./Projects/Personal|./Projects/Smartertravel|./Projects/Smartertravel/keep|" \
  "$(run_script "$shome" "$(script)") $(tree "$shome")"
rm -rf "$shome" && mkdir -p "$shome"
check "a root with every accepted punctuation" "status=0 ./src|./src/kc.v2_x-y|./src/kc.v2_x-y/Personal|" \
  "$(run_script "$shome" "$rendered") $(tree "$shome")"

log ""
if [ ! -e "$MARKER" ]; then
  log "-- apply path: skipped, $MARKER is missing (run this in the sandbox)"
  finish
fi

log "-- apply path ($MARKER exists)"
## the script runs with the HOME of cz ($EXP_DIR/home), not the destination
ahome="$EXP_DIR/home"
init_detected >/dev/null
## init detects the profile (docker or actions, both folders by default); the cases set the flags
off='{"_overrides":{"featureFlags":{"config/directories":{"value":false},"kamontat/directory":{"value":false},"smartertravel/directory":{"value":false}}}}'
st_off="$(flag_override smartertravel/directory '{"value":false}')"
run apply --force --override-data "$off" >/dev/null
check "no group flag: the empty script creates nothing" "no" "$([ -e "$ahome/Projects" ] && echo yes || echo no)"
run apply --force --override-data "$st_off" >/dev/null
check "kamontat/directory: ~/Projects/Personal only" "./Projects/Personal|" \
  "$(tree "$ahome" | tr '|' '\n' | grep '^./Projects/' | tr '\n' '|')"
st_on="$(flag_override smartertravel/directory '{"value":true}')"
run apply --force --override-data "$st_on" >/dev/null
check "smartertravel/directory on: both" "./Projects/Personal|./Projects/Smartertravel|" \
  "$(tree "$ahome" | tr '|' '\n' | grep '^./Projects/' | tr '\n' '|')"
touch "$ahome/Projects/Smartertravel/keep"
run apply --force --override-data "$st_off" >/dev/null
check "smartertravel/directory off later: its folder and its file stay" \
  "./Projects/Personal|./Projects/Smartertravel|./Projects/Smartertravel/keep|" \
  "$(tree "$ahome" | tr '|' '\n' | grep '^./Projects/' | tr '\n' '|')"
run apply --force --override-data "$off" >/dev/null
check "every flag off later: nothing removed" \
  "./Projects/Personal|./Projects/Smartertravel|./Projects/Smartertravel/keep|" \
  "$(tree "$ahome" | tr '|' '\n' | grep '^./Projects/' | tr '\n' '|')"
check "nothing in the destination" "no" "$([ -e "$EXP_DIR/dst/Projects" ] && echo yes || echo no)"
state_file="$EXP_DIR/dst/.local/share/kdf/directories.txt"
check "every flag off: the state file is managed, header only" "yes $(sed -n '/^##/p' <<<"$rendered_state" | wc -l | tr -d ' ')" \
  "$([ -f "$state_file" ] && echo yes || echo no) $(wc -l <"$state_file" | tr -d ' ')"

log ""
log "-- apply path: the state file matches the folders"
run apply --force --override-data "$st_on" >/dev/null
check "state file managed" ".local/share/kdf/directories.txt" "$(run managed | grep -xF .local/share/kdf/directories.txt)"
check "state file is the rendered template" "same" \
  "$(state --override-data "$st_on" | cmp -s - "$state_file" && echo same || echo different)"
check "every folder in the state file exists" "./Projects/Personal|./Projects/Smartertravel|" \
  "$(sed -n 's/^\(.*[^ ]\)  *# flag: .*$/\1/p' "$state_file" | while IFS= read -r d; do [ -d "$ahome/$d" ] && printf './%s|' "$d"; done)"
check "diff after the apply: empty" "" "$(run diff --no-pager --override-data "$st_on")"
diff_out="$(run diff --no-pager --exclude=scripts --override-data "$st_off")"
## the comments align, so the Personal line loses the padding of the longer Smartertravel line
check "diff when smartertravel goes off: its line removed, Personal re-padded" "yes" \
  "$(grep -qxF -- "-$sl" <<<"$diff_out" && grep -qxF -- "-$kl2" <<<"$diff_out" && grep -qxF -- "+$kl" <<<"$diff_out" && echo yes || echo no)"

log ""
log "-- apply path: a folder deleted by hand (README, recovery)"
run apply --force >/dev/null
rm -r "$ahome/Projects/Personal"
run apply --force >/dev/null
check "run_onchange_: a plain apply does not create it again" "no" "$([ -d "$ahome/Projects/Personal" ] && echo yes || echo no)"
run state delete --bucket=entryState --key="$EXP_DIR/dst/.chezmoiscripts/directories.sh" >/dev/null
run apply --force >/dev/null
check "after state delete of the script entry, apply creates it" "yes" "$([ -d "$ahome/Projects/Personal" ] && echo yes || echo no)"

finish
