#!/usr/bin/env bash

## Relied-on behavior: after a run_onchange_ script ran, a change of its rendered text makes
## `chezmoi diff` print the WHOLE new script as a new file (`--- /dev/null`, every line `+`), not
## a diff against the version that last ran; `chezmoi status` only prints ` R <script>`.
## Because of this, every .chezmoiscripts script writes the data it is rendered from to a managed
## state file under ~/.local/share/kdf/ (AGENTS.md, "Scripts"): that file shows a real +/- diff.
## If this test fails because chezmoi now shows a real diff, the state-file workaround for scripts
## can be removed: update the AGENTS.md "Scripts" rule, docs/REDESIGN.md and this table row.

# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "11 run_onchange_ script: diff shows the whole new script"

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

## workaround_note <name> - printed when a check shows that chezmoi behaves differently now
workaround_note() {
  log "        chezmoi $(chezmoi_version) no longer shows a changed run_onchange_ script as a whole new"
  log "        file ($1). If it now shows a real diff against the last run, the state-file"
  log "        workaround for scripts can be removed: see AGENTS.md \"Scripts\" and docs/REDESIGN.md"
  log "        \"Visible script state\"."
}
## check_whole <name> <expected> <actual> - check, with the note on a failure
check_whole() {
  check "$1" "$2" "$3"
  [ "$2" = "$3" ] || workaround_note "$1"
}

check_whole "diff: the script is a new file" "yes" \
  "$(grep -qx 'new file mode 100755' <<<"$diff_out" && grep -qx -- '--- /dev/null' <<<"$diff_out" && echo yes || echo no)"
check_whole "diff: every line, the unchanged ones too, is added" \
  "+#!/bin/sh|+# line one|+# line two new|+# line three|+true|" \
  "$(grep -E '^[+-][^+-]' <<<"$diff_out" | tr '\n' '|')"
check_whole "diff: the line that ran before is not shown as removed" "0" \
  "$(grep -c -x -- '-# line two old' <<<"$diff_out")"
check_whole "status: only R for the script, no content" " R .chezmoiscripts/probe.sh" "$status_out"

finish
