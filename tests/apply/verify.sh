#!/usr/bin/env bash
## Checks the real home after a real `chezmoi init --apply`: the saved answers and what the
## enabled flags wrote. Read-only. For the places that apply for real: the CI runner
## (.github/workflows/main.yaml) and the docker sandbox. Does not call chezmoi, so it also works
## after `--purge-binary`.
##
## Usage: verify.sh <platform> <profile name> <variant>
##   bash tests/apply/verify.sh linux/ubuntu actions lite
set -uo pipefail

marker="/etc/kdf-sandbox"
config="${XDG_CONFIG_HOME:-$HOME/.config}/chezmoi/chezmoi.yaml"
zshrc="$HOME/.zshrc"
failed=0

if [ "$#" -ne 3 ]; then
  sed -n '7,8p' "$0" | sed 's/^## //' >&2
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

## zsh_start - interactive zsh with the applied ~/.zshrc; stdout + stderr, then the status
zsh_start() {
  local status=0
  env -i HOME="$HOME" PATH="$PATH" TERM=dumb zsh -ic exit </dev/null 2>&1 || status=$?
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
  check "is the managed file" "1" "$(grep -c '^## ~/.zshrc: .*Managed by chezmoi' "$zshrc")"
  check "no template text left" "0" "$(grep -c -e '{{' -e '<no value>' "$zshrc")"
  check "zsh -n" "status=0" "$(zsh -n "$zshrc" 2>&1 && echo status=0)"
  check "zsh -ic exit: no output, status 0" "status=0" "$(zsh_start)"
fi

if [ "$failed" -eq 0 ]; then echo "apply verified"; else echo "apply verification FAILED"; fi
exit "$failed"
