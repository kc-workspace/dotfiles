#!/usr/bin/env bash
## tests/apply/verify.sh: accepts the home a real apply leaves and rejects every broken one.
## verify.sh reads $HOME, so every call here gets a temp HOME, never the real one. Without the
## sandbox marker it refuses to run (checked here); the cases on a home need the marker, so they
## run in the sandbox and in CI after the job created it.
# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "06 apply verification (tests/apply/verify.sh)"

vhome="$EXP_DIR/vhome"
mkdir -p "$vhome"

## verify [args...] - run verify.sh on the temp home; output, then the status
verify() {
  local status=0
  env -u XDG_CONFIG_HOME HOME="$vhome" bash "$REPO/tests/apply/verify.sh" "$@" 2>&1 || status=$?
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
## check_refuses <name> <expected message part> [args...] - status 2, nothing checked
check_refuses() {
  local name="$1" expected="$2" output
  shift 2
  output="$(verify "$@")"
  check "$name" "status 2, message, no check" \
    "status $(status_of "$output"), $([[ "$output" == *"$expected"* ]] && echo message || echo "no message"), $(grep -q -e PASS -e FAIL <<<"$output" && echo "ran checks" || echo "no check")"
}
## check_fails_on <name> <expected failed checks> [args...] - status 1 and exactly these checks fail
check_fails_on() {
  local name="$1" expected="$2" output
  shift 2
  output="$(verify "$@")"
  check "$name" "status 1: $expected" "status $(status_of "$output"): $(failed_checks "$output")"
}

log ""
log "-- arguments"
usage="Usage: verify.sh <platform> <profile name> <variant>"
check_refuses "no argument" "$usage"
check_refuses "2 arguments" "$usage" linux/ubuntu actions
check_refuses "4 arguments" "$usage" linux/ubuntu actions lite extra
check_refuses "empty platform" "$usage" "" actions lite
check_refuses "empty profile name" "$usage" linux/ubuntu "" lite
check_refuses "empty variant" "$usage" linux/ubuntu actions ""

log ""
if [ ! -e "$MARKER" ]; then
  log "-- without the marker"
  check_refuses "refuses to run" "$MARKER is missing" linux/ubuntu actions lite
  log "-- cases on a home: skipped, $MARKER is missing (run this in the sandbox)"
  finish
fi

log "-- a real apply ($MARKER exists)"
use_source
run init --promptDefaults >/dev/null
run apply --force >/dev/null
platform="$(render '{{ includeTemplate "cdata/settings/helpers/platform" (dict "context" .) }}')"
name="$(render '{{ includeTemplate "cdata/settings/helpers/profileName" (dict "context" .) }}')"
variant="$(render '{{ includeTemplate "cdata/settings/helpers/variant" (dict "context" .) }}')"
args=("$platform" "$name" "$variant")

## reset_home - the temp home as the apply left it: saved config and ~/.zshrc
reset_home() {
  rm -rf "$vhome"
  mkdir -p "$vhome/.config/chezmoi"
  cp "$EXP_CFG" "$vhome/.config/chezmoi/chezmoi.yaml"
  cp "$EXP_DIR/dst/.zshrc" "$vhome/.zshrc"
}
vconfig="$vhome/.config/chezmoi/chezmoi.yaml"
## edit <file> <sed expression> - change a file of the temp home in place (portable sed)
edit() {
  sed "$2" "$1" >"$1.new" && mv "$1.new" "$1"
}

reset_home
output="$(verify "${args[@]}")"
check "applied home: verified" "status 0: " "status $(status_of "$output"): $(failed_checks "$output")"
check "applied home: every check ran" "10" "$(grep -c '^  PASS  ' <<<"$output")"
mkdir -p "$EXP_DIR/xdg/chezmoi"
mv "$vconfig" "$EXP_DIR/xdg/chezmoi/chezmoi.yaml"
output="$(XDG_CONFIG_HOME="$EXP_DIR/xdg" HOME="$vhome" bash "$REPO/tests/apply/verify.sh" "${args[@]}" 2>&1)" && output+=" status=0"
check "config under XDG_CONFIG_HOME: verified" "apply verified status=0" "${output##*$'\n'}"

log ""
log "-- other answers than the saved ones"
reset_home
check_fails_on "wrong platform" "platform;" other "$name" "$variant"
check_fails_on "wrong profile name" "profile name;" "$platform" other "$variant"
check_fails_on "wrong variant" "profile variant;" "$platform" "$name" other
check_fails_on "variant is only a prefix of the saved one" "profile variant;" "$platform" "$name" "${variant%?}"

log ""
log "-- broken config"
all_answers="platform;profile name;profile variant;"
reset_home && rm "$vconfig"
check_fails_on "config missing" "config exists;" "${args[@]}"
reset_home && : >"$vconfig"
check_fails_on "config empty" "config exists;" "${args[@]}"
reset_home && edit "$vconfig" 's/^  _overrides:$/  _other:/'
check_fails_on "answers under another parent" "$all_answers" "${args[@]}"
reset_home && edit "$vconfig" 's/^data:$/data: {}\
other:/'
check_fails_on "answers under another top-level key" "$all_answers" "${args[@]}"
reset_home && edit "$vconfig" 's/^        variant:/        variantx:/'
check_fails_on "key variantx" "profile variant;" "${args[@]}"
reset_home && edit "$vconfig" 's/^      platform:/        platform:/'
check_fails_on "platform one level too deep" "platform;" "${args[@]}"

log ""
log "-- broken ~/.zshrc"
start="zsh -ic exit: no output, status 0;"
end="runs to the end: helpers are removed, compinit ran;"
managed="managed file: missing lines (header, sections, final compinit);"
reset_home && rm "$vhome/.zshrc"
check_fails_on "missing" "exists;" "${args[@]}"
reset_home && : >"$vhome/.zshrc"
check_fails_on "empty" "exists;" "${args[@]}"
reset_home && echo 'if then' >>"$vhome/.zshrc"
check_fails_on "syntax error" "zsh -n;$start$end" "${args[@]}"
reset_home && echo 'echo hello' >>"$vhome/.zshrc"
check_fails_on "prints output" "$start$end" "${args[@]}"
reset_home && edit "$vhome/.zshrc" 's/^### Cleanup$/&\
return 3/'
check_fails_on "returns before the end" "$start$end" "${args[@]}"
reset_home && edit "$vhome/.zshrc" '/Managed by chezmoi/d'
check_fails_on "header removed" "$managed" "${args[@]}"
reset_home && edit "$vhome/.zshrc" '/^### Cleanup$/d'
check_fails_on "a section removed" "$managed" "${args[@]}"
reset_home && echo '## {{ .left }}' >>"$vhome/.zshrc"
check_fails_on "template text left" "no template text left;" "${args[@]}"
reset_home && echo '## ~/.zshrc: fake. Managed by chezmoi' >"$vhome/.zshrc"
output="$(verify "${args[@]}")"
check "one fake header line: rejected as not the managed file" "status 1, yes" \
  "status $(status_of "$output"), $([[ "$(failed_checks "$output")" == "$managed"* ]] && echo yes || echo no)"

finish
