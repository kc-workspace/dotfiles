#!/usr/bin/env bash

## prompt*Once on first init when stdin is not a TTY (CI, docker)

# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "06 prompt*Once without TTY"

write src/.chezmoi.yaml.tmpl <<'TMPL'
data:
  answer: {{ promptStringOnce . "answer" "Answer" "default" | quote }}
TMPL

if run init >/dev/null; then status=ok; else status=error; fi
check "first init without --promptDefaults fails (no TTY)" "error" "$status"

run init --promptDefaults >/dev/null
check "first init with --promptDefaults uses default" "default" "$(config_value answer)"

rm -f "$EXP_CFG"
run init --promptString "Answer=cli" >/dev/null
check "first init with --promptString uses CLI answer" "cli" "$(config_value answer)"

finish
