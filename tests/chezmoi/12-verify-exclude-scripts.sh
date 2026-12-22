#!/usr/bin/env bash

## With a script in the source, does `chezmoi verify --exclude scripts` (the CI step) pass right
## after an apply, while a changed managed file still fails it? Plain `verify` counts a run_
## script (neither once nor onchange) as never applied, so it fails on a correct apply.

# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "12 verify excludes scripts"

write chezmoi.yaml <<<$'data:\n  name: kdf'
write src/dot_plain <<<'plain'
write src/run_hello.sh <<<$'#!/bin/sh\necho hello >/dev/null'
write src/run_once_setup.sh <<<$'#!/bin/sh\ntrue'

## status <command...> - exit status of a chezmoi run
status() {
  local rc=0
  run "$@" >/dev/null || rc=$?
  printf '%s' "$rc"
}

dst="$EXP_DIR/dst"
check "apply (runs the scripts)" "0" "$(status apply --force)"
check "plain verify fails right after the apply: the run_ script counts as not applied" "1" \
  "$(status verify)"
check "verify --exclude scripts passes right after the apply" "0" \
  "$(status verify --exclude scripts)"

echo "edited" >>"$dst/.plain"
check "verify --exclude scripts still fails on a changed file" "1" \
  "$(status verify --exclude scripts)"
run apply --force >/dev/null
check "verify --exclude scripts passes again after the re-apply" "0" \
  "$(status verify --exclude scripts)"
rm "$dst/.plain"
check "verify --exclude scripts still fails on a missing file" "1" \
  "$(status verify --exclude scripts)"
run apply --force >/dev/null
check "verify --exclude scripts passes after the re-apply" "0" \
  "$(status verify --exclude scripts)"

finish
