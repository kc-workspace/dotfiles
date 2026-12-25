#!/usr/bin/env bash

## Shared setup for tests on the real source (home/). Builds on ../chezmoi/lib.sh: chezmoi runs
## against a temp copy of home/ with an isolated destination, config, state and HOME.

# shellcheck source=SCRIPTDIR/../chezmoi/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/../chezmoi/lib.sh"

## host guard marker: only the sandbox image (docker/*.Dockerfile) and the runner of a CI job
## (.github/workflows/main.yaml) have it
# shellcheck disable=SC2034 # used by the test scripts
MARKER="/etc/kdf-sandbox"
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

## use_source - replace the temp source with a copy of the real home/
use_source() {
  rm -rf "$EXP_SRC"
  cp -R "$REPO/home" "$EXP_SRC"
}

## use_config <platform> <profile name> <variant> - write the config `chezmoi init` would save.
## init itself fails on the host (host guard); execute-template only needs the data.
use_config() {
  write chezmoi.yaml <<YAML
data:
  _overrides:
    settings:
      profile:
        name: "$2"
        variant: "$3"
      platform: "$1"
YAML
}

## init_detected - `chezmoi init --promptDefaults` without the config use_config wrote, so the
## platform, profile and variant are detected (promptStringOnce keeps saved answers): an apply then
## runs the install scripts of the real platform (11)
init_detected() {
  rm -f "$EXP_CFG"
  run init --promptDefaults
}

## overrides <json> - JSON for --override-data that puts <json> under _overrides
overrides() {
  printf '{"_overrides":%s}' "$1"
}

## flag_override <flag> <json> - JSON for --override-data that sets _overrides.featureFlags.<flag>
flag_override() {
  overrides "{\"featureFlags\":{\"$1\":$2}}"
}

## profile_override <platform> <profile name> <variant> - JSON for --override-data that selects
## other layers than the config (printf: bash 3.2 brace-expands "{a,b}" inside "$(...)")
profile_override() {
  printf '{"_overrides":{"settings":{"platform":"%s","profile":{"name":"%s","variant":"%s"}}}}' "$1" "$2" "$3"
}

## check_fails <name> <expected message part> <template> [chezmoi args...] - the render must fail
## and the error must contain the message part
check_fails() {
  local name="$1" expected="$2" status=0 output
  shift 2
  output="$(render "$@" 2>&1)" || status=$?
  if [ "$status" -ne 0 ] && [[ "$output" == *"$expected"* ]]; then
    check "$name" "fails: $expected" "fails: $expected"
  elif [ "$status" -eq 0 ]; then
    check "$name" "fails: $expected" "rendered without an error"
  else
    check "$name" "fails: $expected" "fails with another message (see output above)"
  fi
}

## check_contains <name> <text> <line> - <text> must have a line equal to <line>
check_contains() {
  check "$1" "yes" "$(grep -qxF -- "$3" <<<"$2" && echo yes || echo no)"
}
