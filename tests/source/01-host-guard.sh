#!/usr/bin/env bash

## Host guard: the real source (home/) must do nothing outside the sandbox.
## Runs chezmoi against a temp copy of home/ with an isolated destination / config (../chezmoi/lib.sh),
## so it is safe on the host. Inside the sandbox (marker present) it checks the opposite instead.

# shellcheck source=SCRIPTDIR/../chezmoi/lib.sh
source "$(dirname "$0")/../chezmoi/lib.sh"
title "01 host guard"

marker="/etc/kdf-sandbox"
repo="$(cd "$(dirname "$0")/../.." && pwd)"
rm -rf "$EXP_SRC"
cp -R "$repo/home" "$EXP_SRC"

## add_probes - one throwaway entry of each kind to the temp source; scripts only touch $EXP_DIR
add_probes() {
  write src/dot_kdf-probe <<<'probe'
  write src/dot_config/kdf-probe/file <<<'probe'
  write src/remove_dot_kdf-remove <<<''
  write src/run_kdf-probe.sh <<<"#!/bin/sh
touch '$EXP_DIR/ran-root'"
  write src/.chezmoiscripts/run_once_before_kdf-probe.sh <<<"#!/bin/sh
touch '$EXP_DIR/ran-scripts'"
  write src/.chezmoiexternal.yaml <<<".kdf-external:
  type: file
  url: \"file://$EXP_DIR/external\""
  write src/.chezmoiremove <<<'.kdf-chezmoiremove'
  write external <<<'probe'
  write dst/.kdf-remove <<<'keep'
  write dst/.kdf-chezmoiremove <<<'keep'
}

## dst_files - every path under the destination, sorted
dst_files() {
  (cd "$EXP_DIR/dst" && find . -mindepth 1 | sort | tr '\n' ' ')
}

## ran - scripts that ran
ran() {
  (cd "$EXP_DIR" && find . -maxdepth 1 -name 'ran-*' | sort | tr '\n' ' ')
}

if [ ! -e "$marker" ]; then
  log "   $marker is missing: checking that the guard blocks everything"

  status=0
  output="$(run init --promptDefaults 2>&1)" || status=$?
  check "init fails" "1" "$status"
  check "init fails with the guard message" "yes" \
    "$([[ "$output" == *"v2 is sandbox-only for now; run \`mise run sandbox:start ...\`"* ]] && echo yes || echo no)"
  check "init writes no config" "no" "$([ -e "$EXP_CFG" ] && echo yes || echo no)"

  ## a machine that already has a config (e.g. from v1)
  write chezmoi.yaml <<<'data: {}'
  ## a `!pattern` line would beat `**`, so nothing else may be rendered
  check ".chezmoiignore renders only **" "**" \
    "$(cz execute-template <"$EXP_SRC/.chezmoiignore" | sed 's/[[:space:]]*$//' | grep -v -e '^#' -e '^$' | tr '\n' ' ' | sed 's/ $//')"
  add_probes
  check "managed lists nothing" "" "$(run managed)"
  check "managed --include=scripts,externals lists nothing" "" "$(run managed --include=scripts,externals)"
  check "status lists nothing" "" "$(run status)"
  check "diff is empty" "" "$(run diff)"
  run apply --force >/dev/null
  check "apply writes and removes nothing" "./.kdf-chezmoiremove ./.kdf-remove " "$(dst_files)"
  check "apply runs no script" "" "$(ran)"
  check "the real script exists" "yes" \
    "$([ -f "$EXP_SRC/.chezmoiscripts/run_onchange_after_directories.sh.tmpl" ] && echo yes || echo no)"
  check "apply does not run the real script (no ~/Projects in the HOME of cz)" "no" \
    "$([ -e "$EXP_DIR/home/Projects" ] && echo yes || echo no)"
else
  log "   $marker exists: checking that the guard lets the sandbox through"

  run init --promptDefaults >/dev/null
  check "init writes the config" "yes" "$([ -s "$EXP_CFG" ] && echo yes || echo no)"
  ## the real targets (e.g. .zshrc) are checked by their own tests; here only the probes count
  real="$(run managed)"

  add_probes
  check "managed lists the probes" \
    ".chezmoiscripts/kdf-probe.sh .config .config/kdf-probe .config/kdf-probe/file .kdf-chezmoiremove .kdf-external .kdf-probe .kdf-remove kdf-probe.sh " \
    "$(run managed | grep -vxF -e "$real" | tr '\n' ' ')"
  run apply --force >/dev/null
  check "apply writes and removes the probes" \
    "./.config ./.config/kdf-probe ./.config/kdf-probe/file ./.kdf-external ./.kdf-probe " \
    "$(dst_files | tr ' ' '\n' | grep -vxF -e "./${real//$'\n'/$'\n'./}" | tr '\n' ' ' | sed 's/  *$/ /')"
  check "apply runs the scripts" "./ran-root ./ran-scripts " "$(ran)"
  check "apply runs the real script (~/Projects/Personal in the HOME of cz)" "yes" \
    "$([ -d "$EXP_DIR/home/Projects/Personal" ] && echo yes || echo no)"
fi

finish
