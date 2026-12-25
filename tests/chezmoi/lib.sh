#!/usr/bin/env bash

## Shared helpers for chezmoi behavior tests.
## Each scenario runs chezmoi against an isolated temp source/config/state,
## so the real chezmoi setup is never touched.
##
## Environment:
##   KEEP=1         keep the temp dir after the scenario, and print how to reuse it
##   INTERACTIVE=1  do not redirect stdin, so prompt* functions can ask you on a TTY
##
## Every chezmoi call is printed as `$ cz ...`. To run them yourself:
##   KEEP=1 bash tests/chezmoi/01-data-precedence.sh
##   source <printed-dir>/env.sh
##   cz execute-template '{{ .layer }}'

set -euo pipefail

EXP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/chezmoi-exp.XXXXXX")"
EXP_SRC="$EXP_DIR/src"
EXP_CFG="$EXP_DIR/chezmoi.yaml"
mkdir -p "$EXP_SRC/.chezmoidata" "$EXP_DIR/dst" "$EXP_DIR/home"
## real binary, not the mise shim: the shim needs the real HOME, which cz replaces
EXP_BIN="$(mise which chezmoi 2>/dev/null || command -v chezmoi)"

cat >"$EXP_DIR/env.sh" <<EOF
## source this file to run chezmoi against the experiment dir
export EXP_DIR="$EXP_DIR"
## HOME and XDG_* point into the experiment dir, so templates cannot reach the real home
cz() {
  env HOME="\$EXP_DIR/home" \\
    XDG_CONFIG_HOME="\$EXP_DIR/home/.config" XDG_DATA_HOME="\$EXP_DIR/home/.local/share" \\
    XDG_CACHE_HOME="\$EXP_DIR/home/.cache" XDG_STATE_HOME="\$EXP_DIR/home/.local/state" \\
    "$EXP_BIN" \\
    --source "\$EXP_DIR/src" \\
    --destination "\$EXP_DIR/dst" \\
    --config "\$EXP_DIR/chezmoi.yaml" \\
    --cache "\$EXP_DIR/cache" \\
    --persistent-state "\$EXP_DIR/state.boltdb" \\
    "\$@"
}
EOF
# shellcheck source=/dev/null
source "$EXP_DIR/env.sh"

_cleanup() {
  if [ "${KEEP:-}" = "1" ]; then
    printf '\n## kept: %s\n## reuse: source %s/env.sh && cz <command>\n' "$EXP_DIR" "$EXP_DIR" >&2
  else
    rm -rf "$EXP_DIR"
  fi
}
trap _cleanup EXIT

EXP_FAILED=0
_c_dim=$'\033[2m' _c_cmd=$'\033[36m' _c_ok=$'\033[32m' _c_bad=$'\033[31m' _c_off=$'\033[0m'
if ! [ -t 2 ]; then _c_dim="" _c_cmd="" _c_ok="" _c_bad="" _c_off=""; fi

## log <text> - print to stderr (display only, never captured)
log() { printf '%s\n' "$*" >&2; }

## _show_cmd <args...> - print the command as `$ cz ...` (copy-pasteable after sourcing env.sh)
_show_cmd() {
  local out="$ cz" arg
  for arg in "$@"; do out+=" $(_quote "$arg")"; done
  log ""
  log "${_c_cmd}${out}${_c_off}"
}

## _quote <arg> - shell-quote for display; experiment paths become "$EXP_DIR/..."
_quote() {
  local arg="$1"
  if [[ "$arg" == *"$EXP_DIR"* ]]; then
    arg="${arg//\\/\\\\}" arg="${arg//\"/\\\"}" arg="${arg//\$/\\\$}" arg="${arg//\`/\\\`}"
    printf '"%s"' "${arg//"$EXP_DIR"/\$EXP_DIR}"
  elif [[ "$arg" =~ ^[A-Za-z0-9_./=:,+-]+$ ]]; then
    printf '%s' "$arg"
  else
    printf "'%s'" "${arg//\'/\'\\\'\'}"
  fi
}

## run <args...> - run chezmoi visibly; stdout is still returned for capture
run() {
  _show_cmd "$@"
  local output status=0
  if [ "${INTERACTIVE:-}" = "1" ]; then
    output="$(cz "$@")" || status=$?
  else
    ## --no-tty: chezmoi opens /dev/tty for prompts even when stdin is redirected
    output="$(cz --no-tty "$@" </dev/null)" || status=$?
  fi
  [ -n "$output" ] && printf '%s\n' "$output" | sed "s/^/${_c_dim}  │ /;s/\$/${_c_off}/" >&2
  [ "$status" -ne 0 ] && log "${_c_bad}  └ exit status $status${_c_off}"
  if [ "${1:-}" = "init" ] && [ -f "$EXP_CFG" ]; then
    log "${_c_dim}  generated \$EXP_DIR/chezmoi.yaml:${_c_off}"
    sed "s/^/${_c_dim}  │ /;s/\$/${_c_off}/" "$EXP_CFG" >&2
  fi
  printf '%s' "$output"
  return "$status"
}

## render <template> [args...] - run execute-template visibly, return rendered output
render() {
  local tmpl="$1"
  shift
  run execute-template "$@" "$tmpl"
}

## config_value <key> - print top-level data.<key> from generated config
config_value() {
  sed -n "s/^  $1: //p" "$EXP_CFG" | sed 's/^"\(.*\)"$/\1/'
}

## write <path> - write stdin to a file under the experiment dir, and show it
write() {
  mkdir -p "$(dirname "$EXP_DIR/$1")"
  cat >"$EXP_DIR/$1"
  log ""
  log "${_c_dim}  file \$EXP_DIR/$1:${_c_off}"
  sed "s/^/${_c_dim}  │ /;s/\$/${_c_off}/" "$EXP_DIR/$1" >&2
}

## check <name> <expected> <actual>
check() {
  if [ "$2" = "$3" ]; then
    log "${_c_ok}  PASS  $1${_c_off}"
  else
    log "${_c_bad}  FAIL  $1${_c_off}"
    log "        expected: $2"
    log "        actual:   $3"
    EXP_FAILED=1
  fi
}

## chezmoi_version - installed chezmoi version without "v" (e.g. 2.74.0)
chezmoi_version() {
  chezmoi --version | sed -n 's/^chezmoi version v\([^,]*\).*/\1/p'
}

## pinned_version - version pinned in repo root .chezmoiversion
pinned_version() {
  cat "$(dirname "${BASH_SOURCE[0]}")/../../.chezmoiversion"
}

## title <text>
title() {
  local installed pinned
  installed="$(chezmoi_version)"
  pinned="$(pinned_version)"
  log "== $1 (chezmoi v$installed)"
  if [ "$installed" != "$pinned" ]; then
    log "${_c_bad}   note: installed v$installed differs from .chezmoiversion v$pinned${_c_off}"
  fi
}

finish() {
  exit "$EXP_FAILED"
}
