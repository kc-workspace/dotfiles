#!/usr/bin/env bash

## ~/.local/bin/kdf-verify.sh (home/dot_local/bin/executable_kdf-verify.sh.tmpl) and its helpers
## in ~/.local/bin/.kdf-utils/: managed only with the marker; the rendered script prints the
## information, the expected data and every flag (its verify file's checks while enabled), accepts the
## home a real apply leaves and rejects every broken one. It reads $HOME, so every call here gets a
## temp HOME, never the real one. Without the marker it refuses to run (checked here); the cases on
## a home need the marker, so they run in the sandbox and in CI after the job created it.

# shellcheck disable=SC2088 # "~/..." is a check name or a setting value, not a path
# shellcheck disable=SC2016 # template and shell text in single quotes is meant literally
# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "06 apply verification (~/.local/bin/kdf-verify.sh)"

target=".local/bin/kdf-verify.sh"
util=".local/bin/.kdf-utils/report.sh"
vhome="$EXP_DIR/vhome"
mkdir -p "$vhome"

use_source
## render_bin <dir> [chezmoi args...] - render the real template to <dir>/kdf-verify.sh, with the
## helpers next to it as an apply writes them
render_bin() {
  local dir="$1"
  shift
  mkdir -p "$dir/.kdf-utils"
  cp "$EXP_SRC/dot_local/bin/dot_kdf-utils/report.sh" "$dir/.kdf-utils/report.sh"
  cz execute-template "$@" <"$EXP_SRC/dot_local/bin/executable_kdf-verify.sh.tmpl" >"$dir/kdf-verify.sh" &&
    chmod +x "$dir/kdf-verify.sh"
}
script="$EXP_DIR/bin/kdf-verify.sh"

## verify [VAR=value...] - run the script on the temp home, from another directory than the
## source, with these variables (every KDF_VERIFY_EXPECT_* not given is unset); output, then the
## status
verify() {
  local status=0
  (cd / && env -u XDG_CONFIG_HOME -u NO_COLOR -u KDF_VERIFY_EXPECT_PLATFORM \
    -u KDF_VERIFY_EXPECT_PROFILE_NAME -u KDF_VERIFY_EXPECT_PROFILE_VARIANT \
    HOME="$vhome" "$@" "$script" 2>&1) || status=$?
  printf '\nstatus=%s' "$status"
}
## verify_args [args...] - like verify, with arguments to the script
verify_args() {
  local status=0
  (cd / && env -u XDG_CONFIG_HOME HOME="$vhome" "$script" "$@" 2>&1) || status=$?
  printf '\nstatus=%s' "$status"
}
## status_of <output of verify> - the status
status_of() {
  printf '%s' "${1##*status=}"
}
## failed_checks <output of verify> - names of the failed checks, each followed by ";"
failed_checks() {
  sed -n 's/^  FAIL  \(.*\)$/\1;/p' <<<"$1" | tr -d '\n'
}
## summary_of <output of verify> - the counts line of the summary
summary_of() {
  sed -n 's/^  \([0-9]* passed, [0-9]* failed, [0-9]* skipped\)$/\1/p' <<<"$1"
}
## last_line <output of verify> - the last line the script printed
last_line() {
  grep -v '^status=' <<<"$1" | sed '/^$/d' | tail -n 1
}
## flag_description <flag> - the description of the flag
flag_description() {
  render "{{ (includeTemplate \"cdata/featureFlags/helpers/getObj\" (dict \"context\" . \"flag\" \"$1\") | fromJson).description }}"
}
## flag_block <output> <flag> - the group line of the flag and the line after it, each followed
## by "|" (awk: busybox grep has no --no-group-separator)
flag_block() {
  awk -v group="-- $2: " 'index($0, group) == 1 { print; getline; print }' <<<"$1" | tr '\n' '|'
}
## has_line <output> <line> - yes when the output has the whole line
has_line() {
  grep -qxF -- "$2" <<<"$1" && echo yes || echo no
}
## check_refused <name> <expected message part> <output> - status 2, nothing checked
check_refused() {
  check "$1" "status 2, message, no check" \
    "status $(status_of "$3"), $([[ "$3" == *"$2"* ]] && echo message || echo "no message"), $(grep -q -e PASS -e FAIL <<<"$3" && echo "ran checks" || echo "no check")"
}
## check_fails_on <name> <expected failed checks> [VAR=value...] - status 1 and exactly these
## checks fail
check_fails_on() {
  local name="$1" expected="$2" output
  shift 2
  output="$(verify "$@")"
  check "$name" "status 1: $expected" "status $(status_of "$output"): $(failed_checks "$output")"
}
## check_passes <name> <expected summary> [VAR=value...] - status 0 with these counts
check_passes() {
  local name="$1" expected="$2" output
  shift 2
  output="$(verify "$@")"
  check "$name" "status 0: $expected" "status $(status_of "$output"): $(summary_of "$output")"
}

log ""
log "-- one block per feature flag"
## the template names every flag: one helpers/getVerifyFile call each, in flag name order, so a new flag
## without its line fails here instead of going unchecked. Rendered with a written config, removed
## after, so the real apply below still detects its platform.
use_config "linux/alpine" "docker" "lite"
check "every flag, in flag name order" \
  "$(render '{{ range includeTemplate "cdata/featureFlags/helpers/list" (dict "context" .) | fromJson }}{{ .name }} {{ end }}' 2>/dev/null)" \
  "$(sed -n 's/^{{ includeTemplate "cdata\/featureFlags\/helpers\/getVerifyFile" (dict "context" \. "flag" "\([^"]*\)") }}$/\1/p' \
    "$EXP_SRC/dot_local/bin/executable_kdf-verify.sh.tmpl" | tr '\n' ' ')"
check "verify: a disabled flag gets a note" "kdf_group 'vcs/git: $(render '{{ (includeTemplate "cdata/featureFlags/helpers/getObj" (dict "context" . "flag" "vcs/git") | fromJson).description }}' 2>/dev/null)'|kdf_note 'disabled, not checked'" \
  "$(render '{{ includeTemplate "cdata/featureFlags/helpers/getVerifyFile" (dict "context" . "flag" "vcs/git") }}' \
    --override-data "$(flag_override vcs/git '{"value":false}')" 2>/dev/null | tr '\n' '|')"
check_fails "verify: an unknown flag" 'feature flag "test/nope"' \
  '{{ includeTemplate "cdata/featureFlags/helpers/getVerifyFile" (dict "context" . "flag" "test/nope") }}'
rm -f "$EXP_CFG"

if [ ! -e "$MARKER" ]; then
  log ""
  log "-- without the marker"
  use_config "linux/alpine" "docker" "lite"
  check "script not managed" "" "$(run managed | grep -xF "$target")"
  check "helpers not managed" "" "$(run managed | grep -F ".kdf-utils")"
  render_bin "$EXP_DIR/bin"
  check "rendered: bash -n" "status=0" "$(bash -n "$script" 2>&1 && echo status=0)"
  check_refused "any argument: usage" "Usage: kdf-verify.sh (no arguments)" "$(verify_args extra)"
  check_refused "refuses to run" "$MARKER is missing" "$(verify)"
  rm "$EXP_DIR/bin/.kdf-utils/report.sh"
  check_refused "helper file missing" ".kdf-utils/report.sh is missing" "$(verify)"
  log "-- cases on a home: skipped, $MARKER is missing (run this in the sandbox)"
  finish
fi

log ""
log "-- a real apply ($MARKER exists)"
run init --promptDefaults >/dev/null
run apply --force >/dev/null
applied="$EXP_DIR/dst/$target"
check "script managed" "$target" "$(run managed | grep -xF "$target")"
check "helpers managed" "$util" "$(run managed | grep -xF "$util")"
check "apply writes the script, executable" "yes yes" \
  "$([ -s "$applied" ] && echo yes || echo no) $([ -x "$applied" ] && echo yes || echo no)"
check "apply writes the helpers, not executable" "yes no" \
  "$([ -s "$EXP_DIR/dst/$util" ] && echo yes || echo no) $([ -x "$EXP_DIR/dst/$util" ] && echo yes || echo no)"
render_bin "$EXP_DIR/bin"
check "applied script equals a fresh render" "same" "$(cmp -s "$script" "$applied" && echo same || echo different)"
check "applied helpers equal the source" "same" \
  "$(cmp -s "$EXP_DIR/bin/.kdf-utils/report.sh" "$EXP_DIR/dst/$util" && echo same || echo different)"
check "bash -n" "status=0" "$(bash -n "$applied" 2>&1 && echo status=0)"
platform="$(render '{{ includeTemplate "cdata/settings/helpers/getPlatform" (dict "context" .) }}')"
name="$(render '{{ includeTemplate "cdata/settings/helpers/getProfile" (dict "context" .) }}')"
variant="$(render '{{ includeTemplate "cdata/settings/helpers/getVariant" (dict "context" .) }}')"
check "filled in: the answers" "platform='$platform' profile_name='$name' profile_variant='$variant' " \
  "$(grep -e '^platform=' -e '^profile_name=' -e '^profile_variant=' "$applied" | tr '\n' ' ')"
## the cases run the applied script
script="$applied"

log ""
log "-- arguments and helpers"
check_refused "an argument" "Usage: kdf-verify.sh (no arguments)" "$(verify_args extra)"
check_refused "an empty argument" "Usage: kdf-verify.sh (no arguments)" "$(verify_args "")"
mkdir -p "$EXP_DIR/alone"
cp "$applied" "$EXP_DIR/alone/kdf-verify.sh"
script="$EXP_DIR/alone/kdf-verify.sh"
check_refused "helper file missing" "$EXP_DIR/alone/.kdf-utils/report.sh is missing" "$(verify)"
script="$applied"

## reset_home - the temp home as the apply left it: saved config, ~/.zshrc, ~/.gitconfig, the state
## files ~/.local/share/kdf/dependencies-* and directories.txt, and each folder directories.txt
## lists (the apply script creates them under the HOME of cz, $EXP_DIR/home; the detected docker
## or actions profile gets both)
reset_home() {
  local folder
  rm -rf "$vhome"
  mkdir -p "$vhome/.config/chezmoi" "$vhome/.local/share/kdf"
  cp "$EXP_DIR/dst/.local/share/kdf/directories.txt" "$vhome/.local/share/kdf/directories.txt"
  sed -n 's/^\(.*[^ ]\)  *# flag: .*$/\1/p' "$vhome/.local/share/kdf/directories.txt" | while IFS= read -r folder; do
    mkdir -p "$vhome/$folder"
  done
  cp "$EXP_CFG" "$vhome/.config/chezmoi/chezmoi.yaml"
  cp "$EXP_DIR/dst/.zshrc" "$vhome/.zshrc"
  cp "$EXP_DIR/dst/.gitconfig" "$vhome/.gitconfig"
  cp "$EXP_DIR/dst/.local/share/kdf/"dependencies-* "$vhome/.local/share/kdf/"
}
vconfig="$vhome/.config/chezmoi/chezmoi.yaml"
## edit <file> <sed expression> - change a file of the temp home in place (portable sed)
edit() {
  sed "$2" "$1" >"$1.new" && mv "$1.new" "$1"
}

log ""
log "-- the applied home"
reset_home
output="$(verify)"
check "verified" "status 0: " "status $(status_of "$output"): $(failed_checks "$output")"
check "summary: 4 answers + 2 kamontat/directory + 2 smartertravel/directory + 7 vcs/git + 10 shell/zsh (2 for tools/mise, 1 for tools/neovim) + 3 tools/mise + 3 tools/neovim checks, 3 expect variables skipped" \
  "31 passed, 0 failed, 3 skipped" "$(summary_of "$output")"
check "last line" "apply verified" "$(last_line "$output")"
flags="$(render '{{ len (includeTemplate "cdata/featureFlags/helpers/list" (dict "context" . "enabled" true) | fromJson) }} enabled, {{ len (includeTemplate "cdata/featureFlags/helpers/list" (dict "context" . "enabled" false) | fromJson) }} disabled')"
check "sections, in order" "== Information|== Expected data|== Feature flags ($flags)|== Summary|" \
  "$(grep '^== ' <<<"$output" | tr '\n' '|')"
check "no color codes when not a terminal" "0" "$(grep -c $'\033' <<<"$output")"
real_script="$(cd -P "$(dirname "$applied")" && pwd)/kdf-verify.sh"
chezmoi_line="$(sed -n 's/^  chezmoi  *//p' <<<"$output")"
for line in "platform|$platform" "profile name|$name" "profile variant|$variant" \
  "host|$(uname -n)" "user|$(id -un)" "home|$vhome" "config|$vhome/.config/chezmoi/chezmoi.yaml" \
  "marker|$MARKER (present)" "script|$real_script"; do
  check "information: ${line%%|*}" "yes" "$(has_line "$output" "$(printf '  %-16s %s' "${line%%|*}" "${line#*|}")")"
done
check "information: chezmoi (path and version, or not on PATH)" "yes" \
  "$([[ "$chezmoi_line" == "not on PATH" || "$chezmoi_line" == /*" (v"*")" ]] && echo yes || echo "no: $chezmoi_line")"
description="$(render '{{ (includeTemplate "cdata/featureFlags/helpers/getObj" (dict "context" . "flag" "shell/zsh") | fromJson).description }}')"
check "flags: shell/zsh with its description" "yes" "$(has_line "$output" "-- shell/zsh: $description")"
check "flags: its checks under it" "-- shell/zsh: $description|  file: $vhome/.zshrc|  PASS  exists|" \
  "$(sed -n '/^-- shell\/zsh: /,/^  PASS  exists$/p' <<<"$output" | tr '\n' '|')"
git_description="$(render '{{ (includeTemplate "cdata/featureFlags/helpers/getObj" (dict "context" . "flag" "vcs/git") | fromJson).description }}')"
check "flags: vcs/git with its checks under it" "-- vcs/git: $git_description|  file: $vhome/.gitconfig|  PASS  exists|" \
  "$(sed -n '/^-- vcs\/git: /,/^  PASS  exists$/p' <<<"$output" | tr '\n' '|')"
mkdir -p "$EXP_DIR/xdg/chezmoi"
mv "$vconfig" "$EXP_DIR/xdg/chezmoi/chezmoi.yaml"
check_passes "config under XDG_CONFIG_HOME" "31 passed, 0 failed, 3 skipped" XDG_CONFIG_HOME="$EXP_DIR/xdg"

log ""
log "-- through a symlink in another directory"
reset_home
mkdir -p "$EXP_DIR/links/abs" "$EXP_DIR/links/rel" "$EXP_DIR/links/chain"
ln -s "$applied" "$EXP_DIR/links/abs/kdf-verify"
## relative target, and a link to that link
ln -s "../../dst/$target" "$EXP_DIR/links/rel/kdf-verify"
ln -s ../rel/kdf-verify "$EXP_DIR/links/chain/kdf-verify"
for kind in abs rel chain; do
  script="$EXP_DIR/links/$kind/kdf-verify"
  output="$(verify)"
  check "$kind link: verified" "status 0: " "status $(status_of "$output"): $(failed_checks "$output")"
  check "$kind link: script is the real path" "yes" \
    "$(has_line "$output" "$(printf '  %-16s %s' script "$real_script")")"
done
script="$applied"

log ""
log "-- KDF_VERIFY_EXPECT_*: what the caller expects"
reset_home
p="KDF_VERIFY_EXPECT_PLATFORM" n="KDF_VERIFY_EXPECT_PROFILE_NAME" v="KDF_VERIFY_EXPECT_PROFILE_VARIANT"
output="$(verify)"
check "unset: each skipped" "yes yes yes" "$(has_line "$output" "  SKIP  expected platform ($p not set)") $(has_line \
  "$output" "  SKIP  expected profile name ($n not set)") $(has_line "$output" "  SKIP  expected profile variant ($v not set)")"
check_passes "empty: skipped" "31 passed, 0 failed, 3 skipped" "$p=" "$n=" "$v="
check_passes "platform alone: matches" "32 passed, 0 failed, 2 skipped" "$p=$platform"
check_passes "profile name alone: matches" "32 passed, 0 failed, 2 skipped" "$n=$name"
check_passes "profile variant alone: matches" "32 passed, 0 failed, 2 skipped" "$v=$variant"
check_passes "all three: match" "34 passed, 0 failed, 0 skipped" "$p=$platform" "$n=$name" "$v=$variant"
check_fails_on "platform alone: other" "expected platform ($p);" "$p=other"
check_fails_on "profile name alone: other" "expected profile name ($n);" "$n=other"
other_variant="full"
[ "$variant" = "full" ] && other_variant="lite"
check_fails_on "profile variant alone: $other_variant" "expected profile variant ($v);" "$v=$other_variant"
check_fails_on "all three, variant other: only the variant" "expected profile variant ($v);" \
  "$p=$platform" "$n=$name" "$v=$other_variant"
output="$(verify "$v=$other_variant")"
check "mismatch: expected and actual" "yes yes" "$(has_line "$output" "        expected: $other_variant") $(has_line \
  "$output" "        actual:   $variant")"
check "mismatch: summary and last line" "31 passed, 1 failed, 2 skipped|apply verification FAILED" \
  "$(summary_of "$output")|$(last_line "$output")"

log ""
log "-- other answers saved than the ones the script has"
reset_home && edit "$vconfig" "s|^      platform: .*|      platform: \"other\"|"
check_fails_on "other platform" "saved platform;"
reset_home && edit "$vconfig" "s|^        name: .*|        name: \"other\"|"
check_fails_on "other profile name" "saved profile name;"
reset_home && edit "$vconfig" "s|^        variant: .*|        variant: \"other\"|"
check_fails_on "other variant" "saved profile variant;"
reset_home && edit "$vconfig" "s|^        variant: .*|        variant: \"${variant%?}\"|"
check_fails_on "saved variant is only a prefix of the filled-in one" "saved profile variant;"
reset_home && edit "$vconfig" "s|^        variant: .*|        variant: \"${variant}x\"|"
check_fails_on "filled-in variant is only a prefix of the saved one" "saved profile variant;"
## a script rendered for another profile variant: the same home fails on the variant only
reset_home
render_bin "$EXP_DIR/other" --override-data "$(profile_override "$platform" "$name" "$other_variant")"
script="$EXP_DIR/other/kdf-verify.sh"
check_fails_on "rendered for $name/$other_variant" "saved profile variant;"
script="$applied"

log ""
log "-- broken config"
all_answers="saved platform;saved profile name;saved profile variant;"
reset_home && rm "$vconfig"
check_fails_on "config missing" "config exists;"
check_fails_on "config missing, expect variables still checked" "config exists;expected platform ($p);" "$p=other"
reset_home && : >"$vconfig"
check_fails_on "config empty" "config exists;"
reset_home && edit "$vconfig" 's/^  _overrides:$/  _other:/'
check_fails_on "answers under another parent" "$all_answers"
reset_home && edit "$vconfig" 's/^data:$/data: {}\
other:/'
check_fails_on "answers under another top-level key" "$all_answers"
reset_home && edit "$vconfig" 's/^        variant:/        variantx:/'
check_fails_on "key variantx" "saved profile variant;"
reset_home && edit "$vconfig" 's/^      platform:/        platform:/'
check_fails_on "platform one level too deep" "saved platform;"

log ""
log "-- broken ~/.zshrc"
start="zsh -ic exit: no output, status 0;"
end="runs to the end: helpers are removed, compinit ran;"
managed="managed file: missing lines (header, sections, final compinit);"
active="mise is active (tools/mise);"
## every check that runs zsh, in the order of the shell/zsh verify file
zsh_checks="${start}${end}aliases: settings.aliases;${active}aliases m, mr (tools/mise);alias v (tools/neovim);"
reset_home && rm "$vhome/.zshrc"
check_fails_on "missing" "exists;"
output="$(verify)"
check "missing: summary" "21 passed, 1 failed, 4 skipped" "$(summary_of "$output")"
reset_home && : >"$vhome/.zshrc"
check_fails_on "empty" "exists;"
reset_home && echo 'if then' >>"$vhome/.zshrc"
check_fails_on "syntax error" "zsh -n;$zsh_checks"
reset_home && echo 'echo hello' >>"$vhome/.zshrc"
check_fails_on "prints output" "$zsh_checks"
reset_home && edit "$vhome/.zshrc" 's/^### Cleanup$/&\
return 3/'
check_fails_on "returns before the end" "$start$end"
reset_home && edit "$vhome/.zshrc" '/ activate zsh)"$/d'
check_fails_on "mise activation removed (tools/mise): mise not active, so m and mr should not be set" \
  "${active}aliases m, mr (tools/mise);"
reset_home && edit "$vhome/.zshrc" "/^alias -- e='exit'\$/d"
check_fails_on "alias e of the spec default removed" "aliases: settings.aliases;"
reset_home && echo 'alias c="clear -x"' >>"$vhome/.zshrc"
check_fails_on "alias c of the spec default changed" "aliases: settings.aliases;"
reset_home && edit "$vhome/.zshrc" '/^  alias mr="mise task run"$/d'
check_fails_on "alias mr removed (tools/mise)" "aliases m, mr (tools/mise);"
reset_home && edit "$vhome/.zshrc" '/^alias v="nvim"$/d'
check_fails_on "alias v removed (tools/neovim)" "alias v (tools/neovim);"
reset_home && edit "$vhome/.zshrc" '/Managed by chezmoi/d'
check_fails_on "header removed" "$managed"
reset_home && edit "$vhome/.zshrc" '/^### Cleanup$/d'
check_fails_on "a section removed" "$managed"
reset_home && echo '## {{ .left }}' >>"$vhome/.zshrc"
check_fails_on "template text left" "no template text left;"
reset_home && echo '## ~/.zshrc: fake. Managed by chezmoi' >"$vhome/.zshrc"
output="$(verify)"
check "one fake header line: rejected as not the managed file" "status 1, yes" \
  "status $(status_of "$output"), $([[ "$(failed_checks "$output")" == "$managed"* ]] && echo yes || echo no)"

log ""
log "-- shell/zsh settings.aliases: checked as configured"
## c empty, e overridden, a command with quotes and $, an empty command for another name, and
## keys m, mr and v that the tools parts override (checked with tools/mise and tools/neovim)
aliases_json='{"settings":{"aliases":{"c":"","e":"exit 3","q":"print -r -- \"it'"'"'s $HOME\"","gone":"","m":"other","mr":"","v":"vim"}}}'
render_bin "$EXP_DIR/zshaliases" --override-data "$(flag_override shell/zsh "$aliases_json")"
script="$EXP_DIR/zshaliases/kdf-verify.sh"
check "rendered with settings.aliases: bash -n" "status=0" "$(bash -n "$script" 2>&1 && echo status=0)"
check "the names it checks, in key order; m, mr with tools/mise, v with tools/neovim" "\"\$(zsh_aliases 'c' 'e' 'gone' 'q')\"|" \
  "$(grep -o "\"\$(zsh_aliases '[^)]*)\"" "$script" | tr '\n' '|')"
reset_home
check_fails_on "the applied ~/.zshrc (no settings.aliases): the aliases check fails" "aliases: settings.aliases;"
cz execute-template --override-data "$(flag_override shell/zsh "$aliases_json")" <"$EXP_SRC/dot_zshrc.tmpl" >"$vhome/.zshrc"
check_passes "a ~/.zshrc rendered with the same settings.aliases" "31 passed, 0 failed, 3 skipped"
echo 'alias c="clear"' >>"$vhome/.zshrc"
check_fails_on "an empty command set anyway: c is set" "aliases: settings.aliases;"
cz execute-template --override-data "$(flag_override shell/zsh "$aliases_json")" <"$EXP_SRC/dot_zshrc.tmpl" >"$vhome/.zshrc"
edit "$vhome/.zshrc" '/^alias v="nvim"$/d'
check_fails_on "alias v of the tools part removed: v is the key's vim, checked with tools/neovim" "alias v (tools/neovim);"
cz execute-template --override-data "$(flag_override shell/zsh "$aliases_json")" <"$EXP_SRC/dot_zshrc.tmpl" >"$vhome/.zshrc"
edit "$vhome/.zshrc" '/^  alias m="mise"$/d'
check_fails_on "alias m of the tools part removed: m is the key's other, checked with tools/mise" "aliases m, mr (tools/mise);"
## mise not found: tools-mise.tmpl sets no m, mr, so the key m stays and mr is not set
nomise="$EXP_DIR/nomise"
mkdir -p "$nomise"
for dir in /usr/local/sbin /usr/local/bin /usr/sbin /usr/bin /sbin /bin; do
  for command in "$dir"/*; do
    [ -e "$command" ] || continue
    command_name="${command##*/}"
    [ "$command_name" = mise ] || [ -e "$nomise/$command_name" ] || ln -s "$command" "$nomise/$command_name"
  done
done
cz execute-template --override-data "$(flag_override shell/zsh "$aliases_json")" <"$EXP_SRC/dot_zshrc.tmpl" >"$vhome/.zshrc"
output="$(verify PATH="$nomise")"
check "mise not found: m, mr as settings.aliases makes them, only the mise checks fail" \
  "status 1: mise is active (tools/mise);mise is installed (PATH or a known location);mise --version;" \
  "status $(status_of "$output"): $(failed_checks "$output")"
edit "$vhome/.zshrc" '/^alias -- m=/d'
check_fails_on "mise not found, the key m removed: the m, mr check fails too" \
  "mise is active (tools/mise);aliases m, mr (tools/mise);mise is installed (PATH or a known location);mise --version;" PATH="$nomise"
## a layer that replaces the map and leaves out c, e: they are checked as not set
dropped_json='{"settings":{"aliases":{"ll":"ls -l"}}}'
render_bin "$EXP_DIR/zshdropped" --override-data "$(flag_override shell/zsh "$dropped_json")"
script="$EXP_DIR/zshdropped/kdf-verify.sh"
check "c, e left out: still checked, with ll" "\"\$(zsh_aliases 'c' 'e' 'll')\"|" \
  "$(grep -o "\"\$(zsh_aliases '[^)]*)\"" "$script" | tr '\n' '|')"
check "c, e left out: expected not set" "yes" \
  "$(grep -qF "zsh_aliases_expected 'c' '' 'e' '' 'll' 'ls -l'" "$script" && echo yes || echo no)"
reset_home
check_fails_on "c, e left out, the applied ~/.zshrc (c, e set): the aliases check fails" "aliases: settings.aliases;"
cz execute-template --override-data "$(flag_override shell/zsh "$dropped_json")" <"$EXP_SRC/dot_zshrc.tmpl" >"$vhome/.zshrc"
check_passes "c, e left out: a ~/.zshrc rendered with the same map" "31 passed, 0 failed, 3 skipped"
script="$applied"

log ""
log "-- broken ~/.gitconfig"
gblock="managed file: vcs/git block;"
gparse="git config --list;"
reset_home && rm "$vhome/.gitconfig"
check_fails_on "missing" "exists;"
output="$(verify)"
check "missing: summary" "24 passed, 1 failed, 4 skipped" "$(summary_of "$output")"
reset_home && : >"$vhome/.gitconfig"
check_fails_on "empty" "exists;"
reset_home && echo '[core' >>"$vhome/.gitconfig"
check_fails_on "git cannot read it" "${gparse}core.editor (setting editor);init.defaultBranch (setting defaultBranch);fixed settings: missing keys;"
reset_home && edit "$vhome/.gitconfig" '/^## --- vcs\/git: /d'
check_fails_on "block line removed" "$gblock"
reset_home && edit "$vhome/.gitconfig" 's/^\teditor = .*/\teditor = nano/'
check_fails_on "other editor" "core.editor (setting editor);"
reset_home && edit "$vhome/.gitconfig" 's/^\tdefaultBranch = .*/\tdefaultBranch = trunk/'
check_fails_on "other default branch" "init.defaultBranch (setting defaultBranch);"
reset_home && edit "$vhome/.gitconfig" '/^\tautoSetupRemote = /d'
check_fails_on "a fixed key removed" "fixed settings: missing keys;"
reset_home && echo '## {{ .left }}' >>"$vhome/.gitconfig"
check_fails_on "template text left" "no template text left;"
## settings filled in at apply time: a script rendered with other settings expects them
render_bin "$EXP_DIR/gitset" --override-data "$(flag_override vcs/git '{"settings":{"editor":"it'"'"'s \"ed\"","defaultBranch":"trunk"}}')"
script="$EXP_DIR/gitset/kdf-verify.sh"
check "rendered with other settings: bash -n" "status=0" "$(bash -n "$script" 2>&1 && echo status=0)"
reset_home
check_fails_on "rendered with other settings: the applied home differs" \
  "core.editor (setting editor);init.defaultBranch (setting defaultBranch);"
output="$(verify)"
check "the expected editor, quotes kept" "yes" "$(has_line "$output" "        expected: it's \"ed\"")"
script="$applied"

log ""
log "-- vcs/git disabled: listed, ~/.gitconfig not checked"
render_bin "$EXP_DIR/nogit" --override-data "$(flag_override vcs/git '{"value":false}')"
script="$EXP_DIR/nogit/kdf-verify.sh"
reset_home && rm "$vhome/.gitconfig"
output="$(verify)"
check ".gitconfig missing: verified" "status 0: 24 passed, 0 failed, 3 skipped" \
  "status $(status_of "$output"): $(summary_of "$output")"
check "listed as disabled" "-- vcs/git: $(flag_description vcs/git)|  disabled, not checked|" \
  "$(flag_block "$output" vcs/git)"
script="$applied"

log ""
log "-- shell/zsh disabled: listed, ~/.zshrc not checked"
render_bin "$EXP_DIR/nozsh" --override-data "$(flag_override shell/zsh '{"value":false}')"
script="$EXP_DIR/nozsh/kdf-verify.sh"
reset_home && rm "$vhome/.zshrc"
output="$(verify)"
check ".zshrc missing: verified" "status 0: 21 passed, 0 failed, 3 skipped" \
  "status $(status_of "$output"): $(summary_of "$output")"
check "flags section" "== Feature flags (6 enabled, 1 disabled)|-- shell/zsh: $(flag_description shell/zsh)|  disabled, not checked|" \
  "$(grep '^== Feature flags' <<<"$output")|$(flag_block "$output" shell/zsh)"
reset_home && echo 'if then' >>"$vhome/.zshrc"
check "broken .zshrc: verified" "status 0" "status $(status_of "$(verify)")"
reset_home && rm "$vconfig"
check_fails_on "config missing: still fails" "config exists;"

log ""
log "-- shell/zsh debug.trace or debug.profile enable: the checks that run zsh are skipped"
render_bin "$EXP_DIR/zshdebug" --override-data "$(flag_override shell/zsh '{"settings":{"debug.trace":"enable","debug.profile":"comment"}}')"
script="$EXP_DIR/zshdebug/kdf-verify.sh"
check "rendered: bash -n" "status=0" "$(bash -n "$script" 2>&1 && echo status=0)"
## the applied ~/.zshrc has debug lines commented out: still a valid file for the other checks
reset_home
output="$(verify)"
check "verified, the zsh runs skipped" "status 0, yes" \
  "status $(status_of "$output"), $(grep -qF 'SKIP  the checks that run zsh (debug.trace enable, debug.profile comment: zsh prints debug output)' <<<"$output" && echo yes || echo no)"
check "no zsh -ic check" "0" "$(grep -c 'zsh -ic exit' <<<"$output")"
script="$applied"

log ""
log "-- project folders (kamontat/directory, smartertravel/directory)"
script="$applied"
check "the apply created ~/Projects/Personal and ~/Projects/Smartertravel" "yes yes" \
  "$([ -d "$EXP_DIR/home/Projects/Personal" ] && echo yes || echo no) $([ -d "$EXP_DIR/home/Projects/Smartertravel" ] && echo yes || echo no)"
kdesc="$(render '{{ (includeTemplate "cdata/featureFlags/helpers/getObj" (dict "context" . "flag" "kamontat/directory") | fromJson).description }}')"
reset_home
output="$(verify)"
check "flags: kamontat/directory with its check under it" \
  "-- kamontat/directory: $kdesc|  folder: $vhome/Projects/Personal|  PASS  ~/Projects/Personal is a directory|" \
  "$(sed -n '/^-- kamontat\/directory: /,/^  PASS  ~\/Projects\/Personal is a directory$/p' <<<"$output" | tr '\n' '|')"
check "flags: config/directories has no checks" "yes" \
  "$(has_line "$output" "  no checks (no verify file in .featureFlags/config/directories/)")"
reset_home && rm -r "$vhome/Projects/Personal"
check_fails_on "~/Projects/Personal removed" "~/Projects/Personal is a directory;"
output="$(verify)"
check "removed: summary" "30 passed, 1 failed, 3 skipped" "$(summary_of "$output")"
reset_home && rm "$vhome/.local/share/kdf/directories.txt"
check_fails_on "state file missing" \
  "~/.local/share/kdf/directories.txt lists Projects/Personal;~/.local/share/kdf/directories.txt lists Projects/Smartertravel;"
reset_home && edit "$vhome/.local/share/kdf/directories.txt" '/# flag: kamontat\/directory$/d'
check_fails_on "state file without the line" "~/.local/share/kdf/directories.txt lists Projects/Personal;"
reset_home && edit "$vhome/.local/share/kdf/directories.txt" 's|^Projects/Personal |Projects/other |'
check_fails_on "state file with another folder" "~/.local/share/kdf/directories.txt lists Projects/Personal;"
reset_home && rm -r "$vhome/Projects/Personal" && touch "$vhome/Projects/Personal"
check_fails_on "~/Projects/Personal is a file" "~/Projects/Personal is a directory;"
render_bin "$EXP_DIR/nodir" --override-data "$(flag_override kamontat/directory '{"value":false}')"
script="$EXP_DIR/nodir/kdf-verify.sh"
reset_home && rm -r "$vhome/Projects/Personal"
output="$(verify)"
check "kamontat/directory disabled, no folder: verified" "status 0: 29 passed, 0 failed, 3 skipped" \
  "status $(status_of "$output"): $(summary_of "$output")"
check "kamontat/directory disabled: listed, not checked" "-- kamontat/directory: $(flag_description kamontat/directory)|  disabled, not checked|" \
  "$(flag_block "$output" kamontat/directory)"
script="$applied"
reset_home && rm -r "$vhome/Projects/Smartertravel" &&
  edit "$vhome/.local/share/kdf/directories.txt" '/# flag: smartertravel\/directory$/d'
check_fails_on "smartertravel/directory: no folder, not in the state file" \
  "~/Projects/Smartertravel is a directory;~/.local/share/kdf/directories.txt lists Projects/Smartertravel;"
mkdir -p "$vhome/Projects/Smartertravel"
check_fails_on "smartertravel/directory: folder there, not in the state file" \
  "~/.local/share/kdf/directories.txt lists Projects/Smartertravel;"
echo 'Projects/Smartertravel  # flag: smartertravel/directory' >>"$vhome/.local/share/kdf/directories.txt"
check_passes "smartertravel/directory: folder and line there" "31 passed, 0 failed, 3 skipped"
render_bin "$EXP_DIR/rootdir" --override-data "$(flag_override config/directories '{"settings":{"root":"src/kc.v2_x-y"}}')"
script="$EXP_DIR/rootdir/kdf-verify.sh"
check "rendered with another root: bash -n" "status=0" "$(bash -n "$script" 2>&1 && echo status=0)"
reset_home && mkdir -p "$vhome/src/kc.v2_x-y/Personal" "$vhome/src/kc.v2_x-y/Smartertravel"
edit "$vhome/.local/share/kdf/directories.txt" 's|^Projects/|src/kc.v2_x-y/|'
check_passes "another root: the folder there" "31 passed, 0 failed, 3 skipped"
script="$applied"

log ""
log "-- tools (tools/mise, tools/neovim)"
script="$applied"
system="$(render '{{ index (includeTemplate "cdata/dependencies/internal/installers" (dict "context" .) | fromJson) 0 }}')"
dep_file="dependencies-$system.txt"
[ "$system" = "brew" ] && dep_file="dependencies-$system.Brewfile"
reset_home
output="$(verify)"
mdesc="$(render '{{ (includeTemplate "cdata/featureFlags/helpers/getObj" (dict "context" . "flag" "tools/mise") | fromJson).description }}')"
ndesc="$(render '{{ (includeTemplate "cdata/featureFlags/helpers/getObj" (dict "context" . "flag" "tools/neovim") | fromJson).description }}')"
check "flags: tools/mise with its checks under it" \
  "-- tools/mise: $mdesc|  install method: $system|  PASS  mise is installed (PATH or a known location)|  PASS  mise --version|  PASS  ~/.local/share/kdf/$dep_file lists tools/mise|" \
  "$(sed -n '/^-- tools\/mise: /,/lists tools\/mise$/p' <<<"$output" | tr '\n' '|')"
check "flags: tools/neovim with its checks under it" \
  "-- tools/neovim: $ndesc|  install method: $system|  PASS  nvim is on PATH|  PASS  nvim --version|  PASS  ~/.local/share/kdf/$dep_file lists tools/neovim|" \
  "$(sed -n '/^-- tools\/neovim: /,/lists tools\/neovim$/p' <<<"$output" | tr '\n' '|')"
reset_home && rm "$vhome/.local/share/kdf/$dep_file"
check_fails_on "state file missing" \
  "~/.local/share/kdf/$dep_file lists tools/mise;~/.local/share/kdf/$dep_file lists tools/neovim;"
reset_home && edit "$vhome/.local/share/kdf/$dep_file" '/# flag: tools\/neovim$/d'
check_fails_on "state file without the neovim line" "~/.local/share/kdf/$dep_file lists tools/neovim;"
## a PATH with every command of the usual directories but nvim
nopath="$EXP_DIR/nonvim"
mkdir -p "$nopath"
for dir in /usr/local/sbin /usr/local/bin /usr/sbin /usr/bin /sbin /bin; do
  for command in "$dir"/*; do
    [ -e "$command" ] || continue
    name="${command##*/}"
    [ "$name" = nvim ] || [ -e "$nopath/$name" ] || ln -s "$command" "$nopath/$name"
  done
done
reset_home
check_fails_on "nvim not on PATH" "nvim is on PATH;nvim --version;" PATH="$nopath"
rm -f "$nopath/mise"
check_fails_on "mise and nvim not on PATH" "mise is active (tools/mise);mise is installed (PATH or a known location);mise --version;nvim is on PATH;nvim --version;" PATH="$nopath"
## a known location off PATH (~/.local/bin of the mise.run script; brew prefixes the same way)
mkdir -p "$vhome/.local/bin" && ln -s "$(command -v mise)" "$vhome/.local/bin/mise"
check_fails_on "mise only in ~/.local/bin, not on PATH: found, only the nvim checks fail" "nvim is on PATH;nvim --version;" PATH="$nopath"
render_bin "$EXP_DIR/notools" --override-data '{"_overrides":{"featureFlags":{"tools/mise":{"value":false},"tools/neovim":{"value":false}}}}'
script="$EXP_DIR/notools/kdf-verify.sh"
reset_home && rm "$vhome/.local/share/kdf/$dep_file"
output="$(verify PATH="$nopath")"
check "both disabled, nothing installed: verified" "status 0: 22 passed, 0 failed, 3 skipped" \
  "status $(status_of "$output"): $(summary_of "$output")"
check "both disabled: listed, not checked" \
  "-- tools/mise: $(flag_description tools/mise)|  disabled, not checked|-- tools/neovim: $(flag_description tools/neovim)|  disabled, not checked|" \
  "$(flag_block "$output" tools/mise)$(flag_block "$output" tools/neovim)"
## the mise method of tools/neovim is excluded on alpine (10): render it for debian
render_bin "$EXP_DIR/nvimmise" --override-data '{"_overrides":{"settings":{"platform":"linux/debian","profile":{"name":"docker","variant":"lite"}},"featureFlags":{"tools/neovim":{"value":"mise"}}}}'
script="$EXP_DIR/nvimmise/kdf-verify.sh"
check "tools/neovim with method mise: bash -n" "status=0" "$(bash -n "$script" 2>&1 && echo status=0)"
check "tools/neovim with method mise: nvim through mise, the mise state file" "nvim_method='mise'|kdf_check \"nvim (mise which nvim)\"|" \
  "$(grep -o -e "^nvim_method=.*" -e '^kdf_check "nvim (mise which nvim)"' "$script" | tr '\n' '|')"
check "tools/neovim with method mise: reads dependencies-mise.toml" "yes" \
  "$(grep -qF 'nvim_state="$HOME/.local/share/kdf/dependencies-mise.toml"' "$script" && echo yes || echo no)"
check "tools/neovim with method mise: the nvim of an interactive zsh is the one of mise (shell/zsh)" "1" \
  "$(grep -c '^kdf_check "interactive zsh: nvim is the one of mise"' "$script")"
render_bin "$EXP_DIR/nvimmisenozsh" --override-data '{"_overrides":{"settings":{"platform":"linux/debian","profile":{"name":"docker","variant":"lite"}},"featureFlags":{"shell/zsh":{"value":false},"tools/neovim":{"value":"mise"}}}}'
check "tools/neovim with method mise, shell/zsh disabled: no zsh check" "0" \
  "$(grep -c 'interactive zsh' "$EXP_DIR/nvimmisenozsh/kdf-verify.sh")"
check "tools/mise disabled: no mise check in the shell/zsh checks" "0 1" \
  "$(grep -c 'mise is active' "$EXP_DIR/notools/kdf-verify.sh") $(grep -c '^  kdf_check "mise is active (tools/mise)"' "$applied")"
check "tools/mise, tools/neovim disabled: no tool alias check in the shell/zsh checks" "0 2" \
  "$(grep -c -e 'aliases m, mr' -e 'alias v ' "$EXP_DIR/notools/kdf-verify.sh") $(grep -c -e '^  kdf_check "aliases m, mr (tools/mise)"' -e '^  kdf_check "alias v (tools/neovim)"' "$applied")"
script="$applied"

log ""
log "-- an enabled flag without a verify file"
rm "$EXP_SRC/.featureFlags/shell/zsh/_verify.tmpl"
render_bin "$EXP_DIR/noverify"
script="$EXP_DIR/noverify/kdf-verify.sh"
reset_home && rm "$vhome/.zshrc"
output="$(verify)"
check "listed with a note, nothing checked" "status 0: 21 passed, 0 failed, 3 skipped" \
  "status $(status_of "$output"): $(summary_of "$output")"
check "the note" "yes" "$(has_line "$output" "  no checks (no verify file in .featureFlags/shell/zsh/)")"
check "under the flag" "yes" "$(has_line "$output" "-- shell/zsh: $description")"

finish
