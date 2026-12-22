#!/usr/bin/env bash

## git/config: ~/.gitconfig (home/dot_gitconfig.tmpl) with the plain git settings of the flag, and
## managed only while the flag is enabled. Every key is read back with `git config --file`, so the
## test sees what git sees.
## Rendering runs everywhere (execute-template on a temp copy of home/). The apply path needs the
## sandbox marker, so it runs only in the sandbox; on the host every target is ignored (01).

# shellcheck disable=SC2016 # template text in single quotes is meant literally
# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "07 git/config"

use_source
use_config "linux/alpine" "docker" "lite"

off="$(flag_override git/config '{"value":false}')"

## gitconfig [chezmoi args...] - render the real dot_gitconfig.tmpl
gitconfig() {
  cz execute-template "$@" <"$EXP_SRC/dot_gitconfig.tmpl"
}
## setting <json> - --override-data value that sets git/config settings
setting() {
  flag_override git/config "{\"settings\":$1}"
}
## git_list <file> - every key=value git reads from the file, one per line; "status=<n>" when git
## cannot read it
git_list() {
  local status=0
  git config --file "$1" --list 2>&1 || status=$?
  [ "$status" -eq 0 ] || printf 'status=%s\n' "$status"
}
## git_get <text> <key> - the value git reads for the key from the rendered text
git_get() {
  printf '%s\n' "$1" >"$EXP_DIR/get.gitconfig"
  git config --file "$EXP_DIR/get.gitconfig" --get "$2"
}
## gitconfig_fails <name> <expected message part> <settings json>
gitconfig_fails() {
  local status=0 output
  output="$(gitconfig --override-data "$(setting "$3")" 2>&1)" || status=$?
  if [ "$status" -ne 0 ] && [[ "$output" == *"$2"* ]]; then
    check "$1" "fails: $2" "fails: $2"
  else
    check "$1" "fails: $2" "status $status: $output"
  fi
}

## the keys git reads from the default render: every section the flag manages, nothing else
expected_list="$(cat <<'LIST'
core.editor=vim
core.fsmonitor=false
init.defaultbranch=main
log.decorate=short
blame.coloring=repeatedLines
color.diff=auto
color.status=auto
color.branch=auto
color.ui=auto
color.diff.meta=blue
color.diff.frag=black
color.diff.old=red
color.diff.new=green
color.status.added=green
color.status.changed=yellow
color.status.untracked=cyan
color.branch.current=yellow reverse
color.branch.local=yellow
color.branch.remote=green
color.blame.repeatedlines=gray
color.interactive.help=brightmagenta
alias.b=branch
alias.c=commit
alias.cm=commit -m
alias.ca=commit --amend
alias.co=checkout
alias.st=status
alias.up=pull --rebase origin
alias.pm=push --set-upstream origin main
push.autosetupremote=true
pull.rebase=false
column.ui=auto
rerere.enabled=true
branch.sort=-committerdate
LIST
)"

log ""
log "-- flag and settings (defaults)"
check "enabled in _base" "true" \
  "$(render '{{ includeTemplate "cdata/featureFlags/helpers/isEnabled" (dict "context" . "flag" "git/config") }}')"
check "disabled by _overrides" "false" \
  "$(render '{{ includeTemplate "cdata/featureFlags/helpers/isEnabled" (dict "context" . "flag" "git/config") }}' --override-data "$off")"
check "no requires: shell/zsh off keeps git/config on" "true" \
  "$(render '{{ includeTemplate "cdata/featureFlags/helpers/isEnabled" (dict "context" . "flag" "git/config") }}' \
    --override-data "$(flag_override shell/zsh '{"value":false}')")"
gitconfig >"$EXP_DIR/default.gitconfig"
rendered="$(cat "$EXP_DIR/default.gitconfig")"
check_contains "header" "$rendered" '## ~/.gitconfig: git settings of the git/* feature flags. Managed by chezmoi, do not edit.'
check_contains "git/config block" "$rendered" '## --- git/config: plain settings ---------------------------------------------'
check "git reads every key, exactly these" "$expected_list" "$(git_list "$EXP_DIR/default.gitconfig")"
check "sections, in order" \
  '[core]|[init]|[log]|[blame]|[color]|[color "diff"]|[color "status"]|[color "branch"]|[color "blame"]|[color "interactive"]|[alias]|[push]|[pull]|[column]|[rerere]|[branch]|' \
  "$(grep '^\[' <<<"$rendered" | tr '\n' '|')"
check "no template text left" "0" "$(grep -c -e '{{' -e '<no value>' <<<"$rendered")"

log ""
log "-- sections left out (identity, credentials, lfs, signing, 1Password, includeIf)"
check "no key of a left-out section" "" \
  "$(git_list "$EXP_DIR/default.gitconfig" | grep -iE '^(user|credential|filter|gpg|commit|tag|includeif|url|safe)\.' || true)"
check "no left-out text" "0" \
  "$(grep -ciE -e 'gh auth' -e 'lfs' -e 'gpgsign' -e 'signingkey' -e 'op-ssh-sign' -e '1password' -e 'includeIf' -e 'email' <<<"$rendered")"

log ""
log "-- settings from a later layer"
rendered="$(gitconfig --override-data "$(setting '{"editor":"code --wait","defaultBranch":"trunk"}')")"
check "editor: core.editor" "code --wait" "$(git_get "$rendered" core.editor)"
check "defaultBranch: init.defaultBranch" "trunk" "$(git_get "$rendered" init.defaultBranch)"
check "other keys keep their values" "$(grep -v -e '^core.editor=' -e '^init.defaultbranch=' <<<"$expected_list")" \
  "$(printf '%s\n' "$rendered" >"$EXP_DIR/set.gitconfig" && git_list "$EXP_DIR/set.gitconfig" | grep -v -e '^core.editor=' -e '^init.defaultbranch=')"
rendered="$(gitconfig --override-data "$(setting '{"editor":"nvim -c \"set tw=72\" C:\\tmp '"'"'x'"'"' # ; end"}')")"
check "editor: quotes, backslash, # and ; reach git as given" 'nvim -c "set tw=72" C:\tmp '"'"'x'"'"' # ; end' \
  "$(git_get "$rendered" core.editor)"
rendered="$(gitconfig --override-data "$(setting '{"defaultBranch":"release/v2.0_x-y"}')")"
check "defaultBranch: / . _ - allowed" "release/v2.0_x-y" "$(git_get "$rendered" init.defaultBranch)"

log ""
log "-- settings the template rejects"
gitconfig_fails "editor: empty" 'setting "editor" must be a command on one line, got ""' '{"editor":""}'
gitconfig_fails "editor: blank" 'setting "editor" must be a command on one line, got "  "' '{"editor":"  "}'
gitconfig_fails "editor: two lines" 'setting "editor" must be a command on one line, got "vim\n[user]"' '{"editor":"vim\n[user]"}'
gitconfig_fails "editor: not a string" 'setting "editor" must be string here, got boolean' '{"editor":true}'
gitconfig_fails "defaultBranch: empty" 'setting "defaultBranch" must be a branch name' '{"defaultBranch":""}'
gitconfig_fails "defaultBranch: a space" 'setting "defaultBranch" must be a branch name of letters, digits, `.`, `_`, `/` and `-`, got "my branch"' '{"defaultBranch":"my branch"}'
gitconfig_fails "defaultBranch: not a string" 'setting "defaultBranch" must be string here, got integer' '{"defaultBranch":1}'
gitconfig_fails "unknown setting" 'setting "pullRebase" is not defined' '{"pullRebase":true}'

log ""
log "-- flag off"
rendered="$(gitconfig --override-data "$off")"
check "only the header, no section" "0" "$(grep -c -e '^\[' -e 'git/config' <<<"$rendered")"
check "the verify file renders nothing" "" \
  "$(render '{{ includeTemplate "cdata/featureFlags/helpers/content" (dict "context" . "flag" "git/config" "name" "verify") }}' --override-data "$off")"

log ""
if [ ! -e "$MARKER" ]; then
  log "-- apply path: skipped, $MARKER is missing (run this in the sandbox)"
  finish
fi

log "-- apply path ($MARKER exists)"
ignore() {
  cz execute-template "$@" <"$EXP_SRC/.chezmoiignore" | grep -v '^[[:space:]]*$' | tr '\n' ' '
}
target="$EXP_DIR/dst/.gitconfig"
run init --promptDefaults >/dev/null
check "flag off: .chezmoiignore ignores .gitconfig" "yes" \
  "$([[ " $(ignore --override-data "$off")" == *" .gitconfig "* ]] && echo yes || echo no)"
check "flag off: not managed" "" "$(run managed --override-data "$off" | grep -x '.gitconfig')"
run apply --force --override-data "$off" >/dev/null
check "flag off: apply does not write it" "no" "$([ -e "$target" ] && echo yes || echo no)"
printf '[user]\n\tname = someone\n' >"$target"
run apply --force --override-data "$off" >/dev/null
check "flag off: an existing file is left as it is" "[user]|	name = someone|" "$(tr '\n' '|' <"$target")"
rm "$target"

check "flag on: .chezmoiignore does not ignore .gitconfig" "no" \
  "$([[ " $(ignore)" == *" .gitconfig "* ]] && echo yes || echo no)"
check "flag on: managed" ".gitconfig" "$(run managed | grep -x '.gitconfig')"
run apply --force >/dev/null
check "flag on: apply writes it" "yes" "$([ -s "$target" ] && echo yes || echo no)"
check "applied file is the rendered template" "same" \
  "$(gitconfig | cmp -s - "$target" && echo same || echo different)"
check "applied file: git reads exactly the expected keys" "$expected_list" "$(git_list "$target")"
run apply --force --override-data "$(setting '{"editor":"nano","defaultBranch":"trunk"}')" >/dev/null
check "applied with other settings" "nano trunk" \
  "$(git config --file "$target" --get core.editor) $(git config --file "$target" --get init.defaultBranch)"
check "flag off later: the file is ignored, not removed" "yes" \
  "$(run apply --force --override-data "$off" >/dev/null && [ -e "$target" ] && echo yes || echo no)"

finish
