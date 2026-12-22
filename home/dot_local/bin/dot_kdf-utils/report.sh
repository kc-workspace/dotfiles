# shellcheck shell=bash

## ~/.local/bin/.kdf-utils/report.sh: report helpers for the kdf-* commands. Sourced, not run.
## Managed by chezmoi, do not edit.
##
## Prints sections, aligned key / value lines and PASS / FAIL / SKIP lines, counts them and
## prints a summary. Colors only when stdout is a terminal and NO_COLOR is unset; plain ASCII
## otherwise (CI logs, tests, pipes). Every name starts with kdf_ (functions) or KDF_ (state).
##
##   source "$dir/.kdf-utils/report.sh"
##   kdf_section "Information"
##   kdf_info "platform" "linux/ubuntu"
##   kdf_check "zsh -n" "status=0" "$(zsh -n ~/.zshrc 2>&1 && echo status=0)"
##   kdf_skip "KDF_VERIFY_EXPECT_PLATFORM" "not set"
##   kdf_summary "apply verified" "apply verification FAILED"; exit $?

KDF_PASSED=0
KDF_FAILED=0
KDF_SKIPPED=0

## kdf_color_init - set the KDF_C_* escape codes: empty unless stdout is a terminal and NO_COLOR
## is unset (https://no-color.org); called once when this file is sourced
kdf_color_init() {
  KDF_C_BOLD="" KDF_C_DIM="" KDF_C_PASS="" KDF_C_FAIL="" KDF_C_SKIP="" KDF_C_OFF=""
  if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    KDF_C_BOLD=$'\033[1m' KDF_C_DIM=$'\033[2m' KDF_C_PASS=$'\033[32m'
    KDF_C_FAIL=$'\033[31m' KDF_C_SKIP=$'\033[33m' KDF_C_OFF=$'\033[0m'
  fi
}
kdf_color_init

## kdf_section <title> - a section header, with a blank line before every section but the first
kdf_section() {
  [ -n "${KDF_SECTION_SEEN:-}" ] && echo
  KDF_SECTION_SEEN=1
  printf '%s== %s%s\n' "$KDF_C_BOLD" "$1" "$KDF_C_OFF"
}

## kdf_group <title> - a group inside a section (a feature flag, say)
kdf_group() {
  printf '%s-- %s%s\n' "$KDF_C_BOLD" "$1" "$KDF_C_OFF"
}

## kdf_info <key> <value> - an aligned key / value line (no check)
kdf_info() {
  printf '  %-16s %s\n' "$1" "$2"
}

## kdf_note <text> - an indented line that is not a check
kdf_note() {
  printf '  %s%s%s\n' "$KDF_C_DIM" "$1" "$KDF_C_OFF"
}

## kdf_check <name> <expected> <actual> - PASS when equal; FAIL with both values otherwise
kdf_check() {
  if [ "$2" = "$3" ]; then
    printf '  %sPASS%s  %s\n' "$KDF_C_PASS" "$KDF_C_OFF" "$1"
    KDF_PASSED=$((KDF_PASSED + 1))
  else
    printf '  %sFAIL%s  %s\n' "$KDF_C_FAIL" "$KDF_C_OFF" "$1"
    printf '        expected: %s\n' "$2"
    printf '        actual:   %s\n' "$3"
    KDF_FAILED=$((KDF_FAILED + 1))
  fi
}

## kdf_skip <name> <reason> - a check that did not run
kdf_skip() {
  printf '  %sSKIP%s  %s (%s)\n' "$KDF_C_SKIP" "$KDF_C_OFF" "$1" "$2"
  KDF_SKIPPED=$((KDF_SKIPPED + 1))
}

## kdf_summary <ok text> <failed text> - the counts and the final status line; returns 1 when a
## check failed, 0 otherwise
kdf_summary() {
  kdf_section "Summary"
  printf '  %s passed, %s failed, %s skipped\n' "$KDF_PASSED" "$KDF_FAILED" "$KDF_SKIPPED"
  if [ "$KDF_FAILED" -eq 0 ]; then
    printf '%s%s%s\n' "$KDF_C_PASS" "$1" "$KDF_C_OFF"
    return 0
  fi
  printf '%s%s%s\n' "$KDF_C_FAIL" "$2" "$KDF_C_OFF"
  return 1
}
