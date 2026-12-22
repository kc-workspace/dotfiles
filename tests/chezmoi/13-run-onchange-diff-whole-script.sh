#!/usr/bin/env bash

## Relied-on behavior: after a run_onchange_ script ran, a change of its rendered text makes
## `chezmoi diff` show the WHOLE new script as added, not a diff against the version that last
## ran (no removal line for the old text); `chezmoi status` only reports the script as to be run.
## Because of this, every .chezmoiscripts script writes the data it is rendered from to a managed
## state file under ~/.local/share/kdf/ (AGENTS.md, "Scripts"): that file shows a real +/- diff.
## The checks assert the behavior, not chezmoi's formatting. Only a real diff (the old line shown
## as removed, or the unchanged lines no longer shown as added) says the state-file workaround for
## scripts can be removed; any other failure asks for a manual look.

# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "13 run_onchange_ script: diff shows the whole new script"

write src/.chezmoiscripts/run_onchange_after_probe.sh.tmpl <<'TMPL'
#!/bin/sh
# line one
# line two {{ .value }}
# line three
true
TMPL
write chezmoi.yaml <<<'data: {value: old}'

run apply --force >/dev/null
check "after the apply: diff is empty" "" "$(run diff --no-pager)"
check "after the apply: status is empty" "" "$(run status)"

write chezmoi.yaml <<<'data: {value: new}'
diff_out="$(run diff --no-pager)"
status_out="$(run status)"

## note_removable - a real diff appeared: the workaround can go
note_removable() {
  log "        chezmoi $(chezmoi_version) now shows a changed run_onchange_ script as a real diff"
  log "        against the last run. The state-file workaround for scripts can be removed: see"
  log "        AGENTS.md \"Scripts\", docs/REDESIGN.md \"Visible script state\" and tests/chezmoi/README.md."
}
## note_manual - unexpected output that is not a real diff: says nothing about the workaround
note_manual() {
  log "        unexpected output from chezmoi $(chezmoi_version), and not a real diff: check it by hand"
  log "        (KEEP=1 bash $0) before changing anything; the state-file rule stays."
}
## has <text> <line> - yes when the text has the whole line
has() {
  grep -qxF -- "$2" <<<"$1" && echo yes || echo no
}

## a real diff: the old text shown as removed, or the new line added without the unchanged ones
real="no"
if [ "$(has "$diff_out" '-# line two old')" = yes ] ||
  { [ "$(has "$diff_out" '+# line two new')" = yes ] && [ "$(has "$diff_out" '+# line one')" = no ]; }; then
  real="yes"
fi
check "diff: no real diff against the last run (old text not removed)" "no" "$real"
[ "$real" = "no" ] || note_removable

if [ "$real" = "no" ]; then
  added=""
  for line in '#!/bin/sh' '# line one' '# line two new' '# line three' 'true'; do
    added+="$(has "$diff_out" "+$line") "
  done
  check "diff: every line of the new script, unchanged ones too, is added" "yes yes yes yes yes " "$added"
  [ "$added" = "yes yes yes yes yes " ] || note_manual
fi

## status: a line for the script with R (run) in its status columns
run_line="$(grep -E '^[ A-Z]{2} .*probe\.sh$' <<<"$status_out" | grep -c '^.\?R' || true)"
check "status: the script is to be run" "1" "$run_line"
[ "$run_line" = "1" ] || note_manual

finish
