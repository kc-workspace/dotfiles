#!/usr/bin/env bash
## Checks the real home after a real `chezmoi init --apply`: the saved answers and what the
## enabled flags wrote. For the places that apply for real: the CI runner
## (.github/workflows/main.yaml) and the docker sandbox. Does not call chezmoi, so it also works
## after `--purge-binary`. Writes nothing itself; the interactive zsh it starts writes what any
## zsh start writes (~/.zcompdump).
##
## The ~/.zshrc checks look at the shape of the file (header, sections) and at how it runs. They
## do not compare it with a fresh render: that needs chezmoi, and tests/source/04-shell-zsh.sh
## does it on the apply path.
##
## Usage: verify.sh <platform> <profile name> <variant>
##   bash tests/apply/verify.sh linux/ubuntu actions lite
set -uo pipefail

marker="/etc/kdf-sandbox"
config="${XDG_CONFIG_HOME:-$HOME/.config}/chezmoi/chezmoi.yaml"
zshrc="$HOME/.zshrc"
failed=0

## an empty argument would equal a missing answer
if [ "$#" -ne 3 ] || [ -z "$1" ] || [ -z "$2" ] || [ -z "$3" ]; then
  sed -n '12,13p' "$0" | sed 's/^## //' >&2
  exit 2
fi
if [ ! -e "$marker" ]; then
  echo "$marker is missing: nothing is applied here (host guard); run this in CI or the sandbox" >&2
  exit 2
fi

## check <name> <expected> <actual>
check() {
  if [ "$2" = "$3" ]; then
    echo "  PASS  $1"
  else
    echo "  FAIL  $1"
    echo "        expected: $2"
    echo "        actual:   $3"
    failed=1
  fi
}

## config_value <key>... - scalar at a path of nested block maps in the config (2 space indent,
## the form home/.chezmoi.yaml.tmpl writes); nothing when the path does not exist
config_value() {
  local line indent="" value
  while IFS= read -r line; do
    ## a line above the current level: the map that should hold the key has ended
    if [ -n "$indent" ] && [ -n "${line// /}" ] && [[ "$line" != "$indent"* ]]; then
      return 0
    fi
    [[ "$line" == "$indent$1:"* ]] || continue
    value="${line#"$indent$1:"}"
    if [ "$#" -eq 1 ]; then
      value="${value# }" value="${value#\"}"
      printf '%s' "${value%\"}"
      return 0
    fi
    indent+="  "
    shift
  done <"$config"
}

## missing_lines <line>... - the given lines that are not a whole line of ~/.zshrc; "none" when
## all are there
missing_lines() {
  local line missing=""
  for line in "$@"; do
    grep -qxF -- "$line" "$zshrc" || missing+="[$line] "
  done
  printf '%s' "${missing:-none}"
}

## zsh_run <command> - interactive zsh with the applied ~/.zshrc; stdout + stderr, then the status
zsh_run() {
  local status=0
  env -i HOME="$HOME" PATH="$PATH" TERM=dumb zsh -ic "$1" </dev/null 2>&1 || status=$?
  printf 'status=%s' "$status"
}

echo "== verify apply: $1 $2/$3"

echo "-- saved answers ($config)"
check "config exists" "yes" "$([ -s "$config" ] && echo yes || echo no)"
if [ -s "$config" ]; then
  check "platform" "$1" "$(config_value data _overrides settings platform)"
  check "profile name" "$2" "$(config_value data _overrides settings profile name)"
  check "profile variant" "$3" "$(config_value data _overrides settings profile variant)"
fi

echo "-- shell/zsh ($zshrc)"
check "exists" "yes" "$([ -s "$zshrc" ] && echo yes || echo no)"
if [ -s "$zshrc" ]; then
  check "managed file: missing lines (header, sections, final compinit)" "none" "$(missing_lines \
    '## ~/.zshrc: core zsh only (feature flag shell/zsh). Managed by chezmoi, do not edit.' \
    '### Zsh configuration' '### Cleanup' 'compinit -i')"
  check "no template text left" "0" "$(grep -c -e '{{' -e '<no value>' "$zshrc")"
  check "zsh -n" "status=0" "$(zsh -n "$zshrc" 2>&1 && echo status=0)"
  check "zsh -ic exit: no output, status 0" "status=0" "$(zsh_run exit)"
  ## the last part of the file removes its helpers: still defined means it stopped early
  # shellcheck disable=SC2016 # zsh expands it
  check "runs to the end: helpers are removed, compinit ran" "0 1 status=0" \
    "$(zsh_run 'print -rn -- "$+functions[__zrc_path_prepend] $+functions[compdef] "')"
fi

if [ "$failed" -eq 0 ]; then echo "apply verified"; else echo "apply verification FAILED"; fi
exit "$failed"
