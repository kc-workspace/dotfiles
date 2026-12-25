#!/usr/bin/env bash

## prompt*Once when an answer is already saved in config

# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "07 prompt*Once with cached answer"

write src/.chezmoi.yaml.tmpl <<'TMPL'
data:
  answer: {{ promptStringOnce . "answer" "Answer" "default" | quote }}
TMPL
cached() { printf "data:\n  answer: cached\n" >"$EXP_CFG"; log ""; log "  (reset \$EXP_DIR/chezmoi.yaml to: answer: cached)"; }

cached; run init >/dev/null
check "plain init keeps cached answer (no prompt)" "cached" "$(config_value answer)"

cached; run init --promptString "Answer=cli" >/dev/null
check "--promptString does NOT replace cached answer" "cached" "$(config_value answer)"

cached; if run init --prompt >/dev/null; then status=ok; else status=error; fi
check "--prompt forces re-ask (fails without TTY)" "error" "$status"

cached; run init --prompt --promptString "Answer=cli" >/dev/null
check "--prompt + --promptString replaces cached answer" "cli" "$(config_value answer)"

finish
