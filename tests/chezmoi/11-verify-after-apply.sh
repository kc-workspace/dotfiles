#!/usr/bin/env bash

## After an apply, does `chezmoi verify` pass, and fail (exit 1) as soon as a managed target
## differs from the source: changed contents, a changed mode, a missing file? Unmanaged files and
## files the ignore list leaves out must not count.

# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "11 verify after apply"

write chezmoi.yaml <<<$'data:\n  name: kdf'
write src/dot_plain <<<'plain'
write src/dot_rendered.tmpl <<<'name={{ .name }}'
write src/dot_local/bin/executable_tool.sh <<<'#!/bin/sh'
write src/.chezmoiignore <<<'.ignored'
write src/dot_ignored <<<'ignored'

## status <command...> - exit status of a chezmoi run
status() {
  local rc=0
  run "$@" >/dev/null || rc=$?
  printf '%s' "$rc"
}

dst="$EXP_DIR/dst"
check "verify before apply fails" "1" "$(status verify)"
check "apply" "0" "$(status apply --force)"
check "verify right after apply passes" "0" "$(status verify)"

echo "unmanaged" >"$dst/.unmanaged"
echo "changed" >"$dst/.ignored"
check "an unmanaged file and an ignored target do not count" "0" "$(status verify)"

echo "edited" >>"$dst/.plain"
check "changed contents: verify fails" "1" "$(status verify)"
run apply --force >/dev/null

echo "name=other" >"$dst/.rendered"
check "changed contents of a template target: verify fails" "1" "$(status verify)"
run apply --force >/dev/null

chmod 644 "$dst/.local/bin/tool.sh"
check "lost executable bit: verify fails" "1" "$(status verify)"
run apply --force >/dev/null

rm "$dst/.plain"
check "missing target: verify fails" "1" "$(status verify)"
run apply --force >/dev/null

check "verify after the re-apply passes" "0" "$(status verify)"

finish
