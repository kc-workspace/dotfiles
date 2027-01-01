#!/usr/bin/env bash

## A template that calls abortEmpty renders empty: does chezmoi then write no file, remove an
## existing one (also one it never wrote), not run a script, and still pass
## `verify --exclude scripts`? `managed` still lists both targets: it does not render templates.

# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "14 abortEmpty removes the target, skips the script"

write chezmoi.yaml <<<$'data:\n  on: true'
## text before abortEmpty is dropped too: the whole output is empty
write src/dot_conf.tmpl <<<$'## header\n{{ if not .on }}{{ abortEmpty }}{{ end }}body'
write src/run_onchange_script.sh.tmpl <<<$'{{ if not .on }}{{ abortEmpty }}{{ end }}#!/bin/sh\necho ran >>"$HOME/ran"'

## status <command...> - exit status of a chezmoi run
status() {
  local rc=0
  run "$@" >/dev/null || rc=$?
  printf '%s' "$rc"
}

dst="$EXP_DIR/dst"
ran="$EXP_DIR/home/ran"
run apply --force >/dev/null
check "on: apply writes the file and runs the script" "yes 1" \
  "$([ -s "$dst/.conf" ] && echo yes || echo no) $(wc -l <"$ran" | tr -d ' ')"

write chezmoi.yaml <<<$'data:\n  on: false'
check "off: execute-template renders nothing, the header neither" "" \
  "$(cz execute-template <"$EXP_SRC/dot_conf.tmpl")"
check "off: status shows the file as to be deleted" " D .conf" "$(run status)"
check "off: managed still lists both targets" ".conf script.sh" "$(run managed | tr '\n' ' ' | sed 's/ $//')"
run apply --force >/dev/null
check "off: apply removes the file, does not run the script" "no 1" \
  "$([ -e "$dst/.conf" ] && echo yes || echo no) $(wc -l <"$ran" | tr -d ' ')"
check "off: verify --exclude scripts passes" "0" "$(status verify --exclude scripts)"

echo "mine" >"$dst/.conf"
run apply --force >/dev/null
check "off: apply also removes a file that chezmoi never wrote" "no" \
  "$([ -e "$dst/.conf" ] && echo yes || echo no)"

finish
