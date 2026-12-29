#!/usr/bin/env bash

## Doc comments of the template helpers (home/.chezmoitemplates): every helper starts with a
## TSDoc-style comment (summary, blank line, tags in a fixed order) as AGENTS.md (Templates) says.
## Each check lists the helpers that break its rule; an empty list passes.

# shellcheck disable=SC2329 # the rule functions are called through `each`
# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "13 helper docs"

templates="$REPO/home/.chezmoitemplates"
helpers=()
while IFS= read -r file; do helpers+=("$file"); done < <(cd "$templates" && find . -type f | sed 's|^\./||' | sort)

## doc <helper> - the lines of the doc comment, without its first and last line. The rules read it
## as a here-string, not through a pipe: with pipefail, a reader that stops early (grep -q, awk
## exit) can kill this writer with SIGPIPE, which failed random helpers in the alpine sandbox.
doc() {
  awk 'NR == 1 { next } /^\*\/( -)?\}\}/ { exit } { print }' "$templates/$1"
}
## each <command...> - the helpers for which <command> <helper> fails, one line
each() {
  local helper bad=""
  for helper in "${helpers[@]}"; do "$@" "$helper" || bad="$bad $helper"; done
  echo "${bad# }"
}

opens() { [ "$(head -n 1 "$templates/$1")" = "{{- /*" ] && grep -qE '^\*/( -)?\}\}$' "$templates/$1"; }
## summary on the first line, then one blank line before the first tag
summary() {
  awk '
    NR == 1 { ok = ($0 ~ /^  [^ @]/); next }
    /^  @/ { print (ok && prev == "") ? "ok" : "bad"; done = 1; exit }
    { prev = $0 }
    END { if (!done) print "bad" }
  ' <<<"$(doc "$1")" | grep -qx ok
}
returns() { [ "$(grep -cE '^  @returns \{(json|text|none)\}' <<<"$(doc "$1")")" -eq 1 ]; }
example() { grep -qE '^  @example$' <<<"$(doc "$1")"; }
params() {
  local lines
  lines="$(grep -E '^  @param' <<<"$(doc "$1")" || true)"
  [ -z "$lines" ] || ! grep -vqE '^  @param \{[a-z|]+\} (\.|\[?[a-zA-Z]+\]?) - ' <<<"$lines"
}
## internal/ helpers carry @internal; helpers/ do not
internal() {
  case "$1" in
    */internal/*) grep -qE '^  @internal( |$)' <<<"$(doc "$1")" ;;
    *) ! grep -qE '^  @internal( |$)' <<<"$(doc "$1")" ;;
  esac
}
## tags in the order of AGENTS.md
order() {
  sed -n 's/^  @\([a-z]*\).*/\1/p' <<<"$(doc "$1")" | awk '
    BEGIN { n = split("internal remarks param returns throws see example", t, " "); for (i = 1; i <= n; i++) r[t[i]] = i }
    !($0 in r) { bad = 1 }
    r[$0] < last { bad = 1 }
    { last = r[$0] }
    END { exit bad }
  '
}
width() { ! awk 'NR == 1 || /^\*\/( -)?\}\}/ { if (NR > 1) exit } length > 120 { found = 1 } END { exit !found }' "$templates/$1"; }
## one blank line after a trimmed comment (`*/ -}}`); none after an untrimmed one (`*/}}`), whose
## own newline is the first line of the output
after() {
  awk '
    /^\*\/ -\}\}$/ { getline next_line; exit (next_line == "" ? 0 : 1) }
    /^\*\/\}\}$/ { getline next_line; exit (next_line == "" ? 1 : 0) }
  ' "$templates/$1"
}

log ""
log "-- ${#helpers[@]} helpers"
check "every helper opens with a doc comment" "" "$(each opens)"
check "a summary line, then one blank line before the tags" "" "$(each summary)"
check "one @returns {json | text | none}" "" "$(each returns)"
check "at least one @example" "" "$(each example)"
check "@param {type} name - description ([name] when optional, . for a plain input)" "" "$(each params)"
check "@internal exactly on the internal/ helpers" "" "$(each internal)"
check "tags in order: internal remarks param returns throws see example" "" "$(each order)"
check "doc comment lines at most 120 columns" "" "$(each width)"
check "one blank line between the comment and the code" "" "$(each after)"

finish
