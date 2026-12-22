#!/usr/bin/env bash
## ~/.local/bin/kdf-verify.sh (home/dot_local/bin/executable_kdf-verify.sh.tmpl): managed only with
## the marker; the rendered script accepts the home a real apply leaves and rejects every broken
## one. It reads $HOME, so every call here gets a temp HOME, never the real one. Without the
## marker it refuses to run (checked here); the cases on a home need the marker, so they run in
## the sandbox and in CI after the job created it.
# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "06 apply verification (~/.local/bin/kdf-verify.sh)"

target=".local/bin/kdf-verify.sh"
vhome="$EXP_DIR/vhome"
mkdir -p "$vhome"

use_source
## kdf_verify [chezmoi args...] - render the real template
kdf_verify() {
  cz execute-template "$@" <"$EXP_SRC/dot_local/bin/executable_kdf-verify.sh.tmpl"
}
## render_script <path> [chezmoi args...] - render the template to an executable file
render_script() {
  local path="$1"
  shift
  kdf_verify "$@" >"$path" && chmod +x "$path"
}
script="$EXP_DIR/kdf-verify.sh"

## verify [args...] - run the script on the temp home, from another directory than the source;
## output, then the status. KDF_VERIFY_EXPECT is $expect_case when that is set (also empty),
## and unset otherwise.
verify() {
  local status=0 expect=(-u KDF_VERIFY_EXPECT)
  [ -n "${expect_case+set}" ] && expect=("KDF_VERIFY_EXPECT=$expect_case")
  (cd / && env -u XDG_CONFIG_HOME "${expect[@]}" HOME="$vhome" "$script" "$@" 2>&1) || status=$?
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
## check_fails_on <name> <expected failed checks> - status 1 and exactly these checks fail
check_fails_on() {
  local output
  output="$(verify)"
  check "$1" "status 1: $2" "status $(status_of "$output"): $(failed_checks "$output")"
}

if [ ! -e "$MARKER" ]; then
  log ""
  log "-- without the marker"
  use_config "linux/alpine" "docker" "lite"
  check "not managed" "" "$(run managed | grep -xF "$target")"
  render_script "$script"
  check "rendered: bash -n" "status=0" "$(bash -n "$script" 2>&1 && echo status=0)"
  check_refuses "any argument: usage" "Usage: kdf-verify.sh (no arguments)" extra
  check_refuses "refuses to run" "$MARKER is missing"
  expect_case="linux/alpine docker"
  check_refuses "KDF_VERIFY_EXPECT with 2 words: rejected" "KDF_VERIFY_EXPECT must be"
  unset expect_case
  log "-- cases on a home: skipped, $MARKER is missing (run this in the sandbox)"
  finish
fi

log ""
log "-- a real apply ($MARKER exists)"
run init --promptDefaults >/dev/null
run apply --force >/dev/null
applied="$EXP_DIR/dst/$target"
check "managed" "$target" "$(run managed | grep -xF "$target")"
check "apply writes it, executable" "yes yes" \
  "$([ -s "$applied" ] && echo yes || echo no) $([ -x "$applied" ] && echo yes || echo no)"
render_script "$script"
check "applied file equals a fresh render" "same" "$(cmp -s "$script" "$applied" && echo same || echo different)"
check "bash -n" "status=0" "$(bash -n "$applied" 2>&1 && echo status=0)"
platform="$(render '{{ includeTemplate "cdata/settings/helpers/platform" (dict "context" .) }}')"
name="$(render '{{ includeTemplate "cdata/settings/helpers/profileName" (dict "context" .) }}')"
variant="$(render '{{ includeTemplate "cdata/settings/helpers/variant" (dict "context" .) }}')"
check "expects the saved answers" "expected_platform='$platform' expected_name='$name' expected_variant='$variant' " \
  "$(grep '^expected_' "$applied" | tr '\n' ' ')"
## the cases run the applied script
script="$applied"

log ""
log "-- arguments"
check_refuses "an argument" "Usage: kdf-verify.sh (no arguments)" extra
check_refuses "an empty argument" "Usage: kdf-verify.sh (no arguments)" ""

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

log ""
log "-- the applied home"
reset_home
output="$(verify)"
check "applied home: verified" "status 0: " "status $(status_of "$output"): $(failed_checks "$output")"
check "applied home: every check ran" "10" "$(grep -c '^  PASS  ' <<<"$output")"
mkdir -p "$EXP_DIR/xdg/chezmoi"
mv "$vconfig" "$EXP_DIR/xdg/chezmoi/chezmoi.yaml"
output="$(cd / && XDG_CONFIG_HOME="$EXP_DIR/xdg" HOME="$vhome" "$script" 2>&1)" && output+=" status=0"
check "config under XDG_CONFIG_HOME: verified" "apply verified status=0" "${output##*$'\n'}"

log ""
log "-- other answers saved than the ones the script expects"
reset_home && edit "$vconfig" "s|^      platform: .*|      platform: \"other\"|"
check_fails_on "other platform" "platform;"
reset_home && edit "$vconfig" "s|^        name: .*|        name: \"other\"|"
check_fails_on "other profile name" "profile name;"
reset_home && edit "$vconfig" "s|^        variant: .*|        variant: \"other\"|"
check_fails_on "other variant" "profile variant;"
reset_home && edit "$vconfig" "s|^        variant: .*|        variant: \"${variant%?}\"|"
check_fails_on "saved variant is only a prefix of the expected one" "profile variant;"
reset_home && edit "$vconfig" "s|^        variant: .*|        variant: \"${variant}x\"|"
check_fails_on "expected variant is only a prefix of the saved one" "profile variant;"
## a script rendered for another profile variant: the same home fails on the variant only
other_variant="full"
[ "$variant" = "full" ] && other_variant="lite"
reset_home
script="$EXP_DIR/kdf-verify-other.sh"
render_script "$script" --override-data "$(profile_override "$platform" "$name" "$other_variant")"
check_fails_on "rendered for $name/$other_variant" "profile variant;"
script="$applied"

log ""
log "-- KDF_VERIFY_EXPECT: what the caller expects"
reset_home
expect_case="$platform $name $variant"
output="$(verify)"
check "matching: verified" "status 0: " "status $(status_of "$output"): $(failed_checks "$output")"
check "matching: one more check" "11" "$(grep -c '^  PASS  ' <<<"$output")"
expect_case="  $platform   $name $variant "
check "matching, extra spaces: verified" "status 0" "status $(status_of "$(verify)")"
expected_check="KDF_VERIFY_EXPECT equals the filled-in answers;"
expect_case="other $name $variant"
check_fails_on "other platform" "$expected_check"
expect_case="$platform other $variant"
check_fails_on "other profile name" "$expected_check"
expect_case="$platform $name $other_variant"
check_fails_on "other variant ($other_variant)" "$expected_check"
expect_case=""
output="$(verify)"
check "empty: same as unset (verified, 10 checks)" "status 0: 10" \
  "status $(status_of "$output"): $(grep -c '^  PASS  ' <<<"$output")"
for expect_case in "$platform $name" "$platform $name $variant extra" " " "$platform"; do
  check_refuses "malformed [$expect_case]: rejected" "KDF_VERIFY_EXPECT must be \"<platform> <profile name> <variant>\" (3 words)"
done
unset expect_case

log ""
log "-- broken config"
all_answers="platform;profile name;profile variant;"
reset_home && rm "$vconfig"
check_fails_on "config missing" "config exists;"
reset_home && : >"$vconfig"
check_fails_on "config empty" "config exists;"
reset_home && edit "$vconfig" 's/^  _overrides:$/  _other:/'
check_fails_on "answers under another parent" "$all_answers"
reset_home && edit "$vconfig" 's/^data:$/data: {}\
other:/'
check_fails_on "answers under another top-level key" "$all_answers"
reset_home && edit "$vconfig" 's/^        variant:/        variantx:/'
check_fails_on "key variantx" "profile variant;"
reset_home && edit "$vconfig" 's/^      platform:/        platform:/'
check_fails_on "platform one level too deep" "platform;"

log ""
log "-- broken ~/.zshrc"
start="zsh -ic exit: no output, status 0;"
end="runs to the end: helpers are removed, compinit ran;"
managed="managed file: missing lines (header, sections, final compinit);"
reset_home && rm "$vhome/.zshrc"
check_fails_on "missing" "exists;"
reset_home && : >"$vhome/.zshrc"
check_fails_on "empty" "exists;"
reset_home && echo 'if then' >>"$vhome/.zshrc"
check_fails_on "syntax error" "zsh -n;$start$end"
reset_home && echo 'echo hello' >>"$vhome/.zshrc"
check_fails_on "prints output" "$start$end"
reset_home && edit "$vhome/.zshrc" 's/^### Cleanup$/&\
return 3/'
check_fails_on "returns before the end" "$start$end"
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
log "-- shell/zsh disabled: ~/.zshrc is not checked"
script="$EXP_DIR/kdf-verify-nozsh.sh"
render_script "$script" --override-data "$(flag_override shell/zsh '{"value":false}')"
reset_home && rm "$vhome/.zshrc"
output="$(verify)"
check ".zshrc missing: verified" "status 0: " "status $(status_of "$output"): $(failed_checks "$output")"
check "only the saved answers are checked" "4" "$(grep -c '^  PASS  ' <<<"$output")"
check "says why" "yes" "$(grep -qxF -- "-- shell/zsh: disabled, $vhome/.zshrc not checked" <<<"$output" && echo yes || echo no)"
reset_home && echo 'if then' >>"$vhome/.zshrc"
check "broken .zshrc: verified" "status 0" "status $(status_of "$(verify)")"
reset_home && rm "$vconfig"
check_fails_on "config missing: still fails" "config exists;"

finish
