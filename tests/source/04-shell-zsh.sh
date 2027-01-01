#!/usr/bin/env bash

## shell/zsh: ~/.zshrc (home/dot_zshrc.tmpl) rendered from the flag's settings; while the flag is
## disabled it renders empty (abortEmpty), so chezmoi writes no file and removes an existing one.
## Rendering runs everywhere (execute-template on a temp copy of home/). The apply path needs the
## sandbox marker, so it runs only in the sandbox; on the host every target is ignored (01).

# shellcheck disable=SC2016 # template and zsh text in single quotes is meant literally
# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "04 shell/zsh"

use_source
use_config "linux/alpine" "docker" "lite"

off="$(flag_override shell/zsh '{"value":false}')"

## zshrc [chezmoi args...] - render the real dot_zshrc.tmpl
zshrc() {
  cz execute-template "$@" <"$EXP_SRC/dot_zshrc.tmpl"
}
## setting <json> - --override-data value that sets shell/zsh settings
setting() {
  flag_override shell/zsh "{\"settings\":$1}"
}
## zshrc_fails <name> <expected message part> <settings json>
zshrc_fails() {
  local status=0 output
  output="$(zshrc --override-data "$(setting "$3")" 2>&1)" || status=$?
  if [ "$status" -ne 0 ] && [[ "$output" == *"$2"* ]]; then
    check "$1" "fails: $2" "fails: $2"
  else
    check "$1" "fails: $2" "status $status: $output"
  fi
}
## zsh_run <home> <command> - interactive zsh with <home>/.zshrc; stdout + stderr, then the status
zsh_run() {
  local status=0
  env -i HOME="$1" ZDOTDIR="$1" PATH="$PATH" TERM=dumb zsh -ic "$2" </dev/null 2>&1 || status=$?
  printf 'status=%s' "$status"
}

log ""
log "-- flag and settings (defaults)"
check "enabled in _base" "true" \
  "$(render '{{ includeTemplate "cdata/featureFlags/helpers/isEnabled" (dict "context" . "flag" "shell/zsh") }}')"
check "disabled by _overrides" "false" \
  "$(render '{{ includeTemplate "cdata/featureFlags/helpers/isEnabled" (dict "context" . "flag" "shell/zsh") }}' --override-data "$off")"
rendered="$(zshrc)"
check_contains "integer setting: history.size" "$rendered" 'export HISTSIZE=1000'
check_contains "integer setting: history.size (SAVEHIST)" "$rendered" 'export SAVEHIST=1000'
check_contains "boolean setting: history.shared" "$rendered" 'setopt HIST_IGNORE_ALL_DUPS SHARE_HISTORY'
check "string setting: keymap auto sets no keymap" "0" "$(grep -cE '^bindkey -[ev]$' <<<"$rendered")"
keymap_spec='{{ includeTemplate "cdata/featureFlags/helpers/getSpec" (dict "context" . "flag" "shell/zsh" "key" "settings.keymap") }}'
check "keymap spec: auto has no data" "{}" "$(render "$keymap_spec")"
check "keymap spec: emacs selects bindkey -e" '{"bindkey":"-e"}' "$(render "$keymap_spec" --override-data "$(setting '{"keymap":"emacs"}')")"
check "keymap spec: vi selects bindkey -v" '{"bindkey":"-v"}' "$(render "$keymap_spec" --override-data "$(setting '{"keymap":"vi"}')")"
check_contains "string setting: keymap emacs sets bindkey -e" "$(zshrc --override-data "$(setting '{"keymap":"emacs"}')")" 'bindkey -e'
check "title.mode spec is a list: no data" "[]" \
  "$(render '[{{ includeTemplate "cdata/featureFlags/helpers/getSpec" (dict "context" . "flag" "shell/zsh" "key" "settings.title.mode") }}]')"
check_contains "string setting: title.mode path sets the title" "$rendered" 'precmd_functions+=(__ztitle)'
check_contains "list setting: title.pathPrefixes" "$rendered" '  "[TMP]:/tmp"'
check "list setting: paths is empty, nothing added" "0" "$(grep -c 'settings.paths' <<<"$rendered")"
check "no template text left" "0" "$(grep -c -e '{{' -e '<no value>' <<<"$rendered")"

log ""
log "-- debug.trace, debug.profile: none, comment (default), enable"
## debug_lines <trace> <profile> - the debug lines of the rendered ~/.zshrc, each followed by "|",
## then the last byte (a newline: the file ends with one)
debug_lines() {
  local file="$EXP_DIR/debug-zshrc" json
  ## printf: bash 3.2 brace-expands "{a,b}" inside "$(...)" (lib.sh)
  json="$(printf '{"debug.trace":"%s","debug.profile":"%s"}' "$1" "$2")"
  zshrc --override-data "$(setting "$json")" >"$file"
  grep -E '^(# )?(set -x|zmodload zsh/zprof|zprof)' "$file" | tr '\n' '|'
  tail -c 1 "$file" | od -An -c | tr -d ' '
}
check "default: both commented out" "# set -x ## Enabled debug mode|# zmodload zsh/zprof|# zprof|\\n" \
  "$(zshrc >"$EXP_DIR/debug-zshrc"; grep -E '^(# )?(set -x|zmodload zsh/zprof|zprof)' "$EXP_DIR/debug-zshrc" | tr '\n' '|'; tail -c 1 "$EXP_DIR/debug-zshrc" | od -An -c | tr -d ' ')"
check "none none: no line" "\\n" "$(debug_lines none none)"
check "enable enable: the lines run" "set -x ## Enabled debug mode|zmodload zsh/zprof|zprof|\\n" "$(debug_lines enable enable)"
check "comment none: only set -x, commented out" "# set -x ## Enabled debug mode|\\n" "$(debug_lines comment none)"
check "none enable: only zsh/zprof, at the top and the end" "zmodload zsh/zprof|zprof|\\n" "$(debug_lines none enable)"
check "set -x and zmodload right after the header, one blank line between" \
  "##   - zsh||set -x ## Enabled debug mode|zmodload zsh/zprof||### H1===================================|" \
  "$(debug_lines enable enable >/dev/null; sed -n 5,10p "$EXP_DIR/debug-zshrc" | tr '\n' '|')"
check "none none: the header, one blank line, the first section" "##   - zsh||### H1===================================|" \
  "$(debug_lines none none >/dev/null; sed -n 5,7p "$EXP_DIR/debug-zshrc" | tr '\n' '|')"
## the lines come from the data of each choice (map choices), so the parts have no branch per choice
check "debug parts: no if / eq / ternary, the choice data gives the lines" "0" \
  "$(cat "$EXP_SRC/.featureFlags/shell/zsh/debug-start.tmpl" "$EXP_SRC/.featureFlags/shell/zsh/debug-end.tmpl" | grep -cE '\{\{-? *(if|else)\b|\b(eq|ne|ternary) ')"
zshrc_fails "debug.trace: unknown name (spec)" 'setting "debug.trace" must be one of "comment", "enable", "none" (_definitions.featureFlags.shell/zsh.spec.settings.debug.trace.choices), got "on"' '{"debug.trace":"on"}'
zshrc_fails "debug.profile: not a string" 'setting "debug.profile" must be string (_definitions.featureFlags.shell/zsh.spec.settings.debug.profile.type str), got boolean: true' '{"debug.profile":true}'

log ""
log "-- settings from a later layer"
rendered="$(zshrc --override-data "$(setting '{"history.size":50000,"history.shared":false,"keymap":"vi","paths":["$HOME/bin","/opt/tools/bin"]}')")"
check_contains "integer" "$rendered" 'export HISTSIZE=50000'
check_contains "boolean" "$rendered" 'unsetopt SHARE_HISTORY'
check_contains "string" "$rendered" 'bindkey -v'
check "list: every entry, the first one prepended last" \
  '__zrc_path_prepend "/opt/tools/bin" __zrc_path_prepend "$HOME/bin" ' \
  "$(grep -A2 'settings.paths' <<<"$rendered" | grep '^__zrc_path_prepend' | tr '\n' ' ')"

log ""
log "-- title: the <group>/directory folders first, then title.pathPrefixes"
## mapping [chezmoi args...] - the entries of __ztitle_mapping as zsh reads them (HOME=/h,
## TMPDIR=/t/), each followed by "|"
mapping() {
  local block
  block="$(zshrc "$@" | sed -n '/^__ztitle_mapping=($/,/^)$/p')"
  [ -n "$block" ] || return 0
  env -i HOME=/h TMPDIR=/t/ PATH="$PATH" zsh -fc "$block"$'\n''for e in "${__ztitle_mapping[@]}"; do print -rn -- "$e|"; done'
}
use_config "darwin" "machine" "full"
check "darwin machine: [PS] and [ST], then the default title.pathPrefixes" \
  '[PS]:/h/Projects/Personal|[ST]:/h/Projects/Smartertravel|[TMP]:/tmp|[TMP]:/t|' "$(mapping)"
check "darwin machine/minimal: [PS] and [ST]" '[PS]:/h/Projects/Personal|[ST]:/h/Projects/Smartertravel|[TMP]:/tmp|[TMP]:/t|' \
  "$(mapping --override-data "$(profile_override darwin machine minimal)")"
use_config "linux/alpine" "docker" "lite"
check "linux/alpine docker/lite: [PS] and [ST]" '[PS]:/h/Projects/Personal|[ST]:/h/Projects/Smartertravel|[TMP]:/tmp|[TMP]:/t|' "$(mapping)"
for combination in "linux/ubuntu machine lite" "linux/ubuntu machine full" "linux/debian docker full" \
  "linux/ubuntu docker lite" "linux/ubuntu actions lite" "linux/ubuntu actions full"; do
  # shellcheck disable=SC2086 # split into the three arguments
  check "$combination: [PS] and [ST]" '[PS]:/h/Projects/Personal|[ST]:/h/Projects/Smartertravel|[TMP]:/tmp|[TMP]:/t|' "$(mapping --override-data "$(profile_override $combination)")"
done
for combination in "linux/ubuntu machine minimal" "linux/alpine docker minimal" "linux/debian docker minimal" \
  "linux/ubuntu docker minimal"; do
  # shellcheck disable=SC2086 # split into the three arguments
  check "$combination: [PS], no [ST]" '[PS]:/h/Projects/Personal|[TMP]:/tmp|[TMP]:/t|' "$(mapping --override-data "$(profile_override $combination)")"
done
for platform in linux/alpine linux/debian linux/ubuntu; do
  check "$platform docker/none: neither" '[TMP]:/tmp|[TMP]:/t|' \
    "$(mapping --override-data "$(profile_override "$platform" docker none)")"
done
## the cases below change one flag or setting on top of docker/minimal (kamontat/directory only)
use_config "linux/alpine" "docker" "minimal"
check "shortName and name from a later layer change the label and the folder" \
  '[ME]:/h/Projects/home|[TMP]:/tmp|[TMP]:/t|' \
  "$(mapping --override-data "$(flag_override kamontat/directory '{"settings":{"shortName":"me","name":"home"}}')")"
check "config/directories root from a later layer" '[PS]:/h/src/kc/Personal|[TMP]:/tmp|[TMP]:/t|' \
  "$(mapping --override-data "$(flag_override config/directories '{"settings":{"root":"src/kc"}}')")"
check "kamontat/directory off: no [PS]" '[TMP]:/tmp|[TMP]:/t|' \
  "$(mapping --override-data "$(flag_override kamontat/directory '{"value":false}')")"
check "smartertravel/directory on: [ST] after [PS]" \
  '[PS]:/h/Projects/Personal|[ST]:/h/Projects/Smartertravel|[TMP]:/tmp|[TMP]:/t|' \
  "$(mapping --override-data "$(flag_override smartertravel/directory '{"value":true}')")"
check "title.pathPrefixes after the folders" '[PS]:/h/Projects/Personal|[X]:/x|' \
  "$(mapping --override-data "$(setting '{"title.pathPrefixes":["[X]:/x"]}')")"
## dir_mapping <root> - the entries for a config/directories root from a later layer
dir_mapping() {
  mapping --override-data "$(flag_override config/directories "{\"settings\":{\"root\":$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g; s/^/"/; s/$/"/')}}")"
}
## root and name accept only letters, digits, . _ - and / (09-directories.sh rejects every other
## character, backticks and quotes included); the folder is still written in single quotes after
## "$HOME", so only $HOME is expanded
check_contains "entry: only \$HOME expanded, the folder in single quotes" "$(zshrc)" \
  '  "[PS]:$HOME"'"'/Projects/Personal'"
check "root with every accepted punctuation: literal" \
  '[PS]:/h/src/kc.v2_x-y/Personal|[TMP]:/tmp|[TMP]:/t|' "$(dir_mapping 'src/kc.v2_x-y')"
check "title.pathPrefixes stay expanded by zsh" '[PS]:/h/Projects/Personal|[H]:/h/x|[T]:/t|' \
  "$(mapping --override-data "$(setting '{"title.pathPrefixes":["[H]:$HOME/x","[T]:${TMPDIR%/}"]}')")"
rendered="$(zshrc --override-data "$(flag_override kamontat/directory '{"settings":{"shortName":"PS"}}')" 2>&1 || true)"
check "a bad directory setting fails the title render" "yes" \
  "$([[ "$rendered" == *'setting "shortName" must be lowercase letters and digits; got "PS"'* ]] && echo yes || echo no)"
use_config "linux/alpine" "docker" "lite"

log ""
log "-- settings the flag or the template rejects"
zshrc_fails "keymap: unknown name (spec)" 'feature flag "shell/zsh" (_overrides.featureFlags.shell/zsh): setting "keymap" must be one of "auto", "emacs", "vi" (_definitions.featureFlags.shell/zsh.spec.settings.keymap.choices), got "nano"' '{"keymap":"nano"}'
zshrc_fails "keymap: not a string" 'setting "keymap" must be string (_definitions.featureFlags.shell/zsh.spec.settings.keymap.type str), got boolean: true' '{"keymap":true}'
zshrc_fails "history.size: not an integer" 'setting "history.size" must be integer (_definitions.featureFlags.shell/zsh.spec.settings.history.size.type int), got string: "big"' '{"history.size":"big"}'
zshrc_fails "history.size: below 1" 'setting "history.size" must be an integer >= 1, got 0' '{"history.size":0}'
rendered="$(zshrc --override-data "$(setting '{"title.mode":"none"}')")"
check "title.mode: none renders no title section" "0" "$(grep -c -e 'Zsh title' -e '__ztitle' <<<"$rendered")"
check_contains "title.mode: none keeps the next section" "$rendered" '### Cleanup'
rendered="$(zshrc --override-data "$(setting '{"title.pathPrefixes":[]}')")"
check_contains "title.pathPrefixes: [] still sets the title" "$rendered" 'precmd_functions+=(__ztitle)'
check "title.pathPrefixes: [] leaves only the folders" '[PS]:/h/Projects/Personal|[ST]:/h/Projects/Smartertravel|' \
  "$(mapping --override-data "$(setting '{"title.pathPrefixes":[]}')")"
zshrc_fails "title.mode: unknown name (spec)" 'setting "title.mode" must be one of "none", "path" (_definitions.featureFlags.shell/zsh.spec.settings.title.mode.choices), got "off"' '{"title.mode":"off"}'
zshrc_fails "title.mode: not a string" 'setting "title.mode" must be string (_definitions.featureFlags.shell/zsh.spec.settings.title.mode.type str), got boolean: false' '{"title.mode":false}'
zshrc_fails "title.pathPrefixes: not a list" 'setting "title.pathPrefixes" must be list (_definitions.featureFlags.shell/zsh.spec.settings.title.pathPrefixes.type list), got boolean' '{"title.pathPrefixes":true}'
zshrc_fails "title: a setting group is not a setting" 'setting "title" is not defined in _definitions.featureFlags.shell/zsh.spec.settings (defined: aliases, debug.profile, debug.trace, history.shared, history.size, keymap, paths, title.mode, title.pathPrefixes)' '{"title":false}'
zshrc_fails "title: a nested map gets a dotted-name hint" 'setting "title" is a setting group, not a setting; write each setting with its dotted name (title.mode)' '{"title":{"mode":"none"}}'
zshrc_fails "old flat key" 'setting "historySize" is not defined' '{"historySize":10}'
zshrc_fails "history.shared: not a boolean" 'setting "history.shared" must be boolean (_definitions.featureFlags.shell/zsh.spec.settings.history.shared.type bool), got string: "yes"' '{"history.shared":"yes"}'
zshrc_fails "paths: not a list" 'setting "paths" must be list (_definitions.featureFlags.shell/zsh.spec.settings.paths.type list), got string' '{"paths":"/opt/bin"}'

log ""
log "-- aliases: settings.aliases, spec default c, e (general-alias.tmpl)"
## alias_lines [settings json] - the alias lines of the Zsh alias section, each followed by "|"
alias_lines() {
  local args=()
  [ -n "${1:-}" ] && args=(--override-data "$(setting "$1")")
  zshrc ${args[@]+"${args[@]}"} | sed -n '/^### Zsh alias$/,/^### H2/p' | grep -E '^(un)?alias ' | tr '\n' '|'
}
check "default: c, e from the spec default, in single quotes" "alias -- c='clear'|alias -- e='exit'|" "$(alias_lines)"
check "default: the settings.aliases part" "1" "$(zshrc | grep -c '^## shell/zsh settings.aliases, in key order$')"
check "no hard-coded alias left in the template" "0" \
  "$(grep -cE '^(un)?alias [^-]' "$EXP_SRC/.featureFlags/shell/zsh/general-alias.tmpl")"
check "a layer replaces the whole map: c, e gone" "alias -- ll='ls -l'|" "$(alias_lines '{"aliases":{"ll":"ls -l"}}')"
check "a layer that repeats c, e keeps them" "alias -- c='clear'|alias -- e='exit'|alias -- ll='ls -l'|" \
  "$(alias_lines '{"aliases":{"c":"clear","e":"exit","ll":"ls -l"}}')"
base_aliases='{"_base":{"featureFlags":{"shell/zsh":{"settings":{"aliases":{"c":"clear","ll":"ls -l"}}}}}}'
check "a _base layer replaces the spec default (e omitted: gone)" "alias -- c='clear'|alias -- ll='ls -l'|" \
  "$(zshrc --override-data "$base_aliases" | sed -n '/^### Zsh alias$/,/^### H2/p' | grep -E '^(un)?alias ' | tr '\n' '|')"
check "an empty map: no alias, no settings.aliases part" "|0" \
  "$(alias_lines '{"aliases":{}}')|$(zshrc --override-data "$(setting '{"aliases":{}}')" | grep -c 'settings.aliases, in key order')"
## 20 keys: without the sort, Go map order would come out sorted about once in 20! renders
order_json="" order_expected=""
for n in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20; do
  order_json="$order_json,\"k$n\":\"cmd$n\""
  order_expected="${order_expected}alias -- k$n='cmd$n'|"
done
check "several (20 keys): in key order" "$order_expected" "$(alias_lines "{\"aliases\":{${order_json#,}}}")"
check "an empty command: nothing (no unalias)" "alias -- e='exit'|" \
  "$(alias_lines '{"aliases":{"c":"","e":"exit","gone":""}}')"
check "every command empty: no alias, no settings.aliases part" "|0" \
  "$(alias_lines '{"aliases":{"c":"","e":""}}')|$(zshrc --override-data "$(setting '{"aliases":{"c":"","e":""}}')" | grep -c 'settings.aliases, in key order')"
check "no unalias at all" "0" \
  "$(zshrc --override-data "$(setting '{"aliases":{"c":"","e":"","gone":""}}')" | grep -c '^unalias ')"
check "never an empty alias" "0" \
  "$(zshrc --override-data "$(setting '{"aliases":{"c":"","e":"","gone":""}}')" | grep -cE "^alias .*=(''|\"\")$")"
check "quotes and \$: single quotes, each ' as '\\''" \
  "alias -- q='echo \"it'\\''s \$HOME\" \`date\`'|" \
  "$(alias_lines '{"aliases":{"q":"echo \"it'"'"'s $HOME\" `date`"}}')"
check "a name with shell characters: in single quotes, a bare name when safe" "alias -- -d='date'|alias -- 'a;b'='true'|" \
  "$(alias_lines '{"aliases":{"a;b":"true","-d":"date"}}')"
invalid="is not a valid zsh alias name (not empty; no =, quote, backtick, backslash, whitespace, control or invisible character)"
zshrc_fails "aliases: a name with a space" "setting \"aliases\": \"a b\" $invalid" '{"aliases":{"a b":"x"}}'
zshrc_fails "aliases: a name with =" "setting \"aliases\": \"a=b\" $invalid" '{"aliases":{"a=b":"x"}}'
zshrc_fails "aliases: a name with a quote" "setting \"aliases\": \"it's\" $invalid" '{"aliases":{"it'"'"'s":"x"}}'
zshrc_fails "aliases: a name with a backslash" "setting \"aliases\": \"a\\\\b\" $invalid" '{"aliases":{"a\\b":"x"}}'
zshrc_fails "aliases: an empty name" "setting \"aliases\": \"\" $invalid" '{"aliases":{"":"x"}}'
zshrc_fails "aliases: a name with a backtick" "setting \"aliases\": \"a\`b\" $invalid" '{"aliases":{"a`b":"x"}}'
zshrc_fails "aliases: a name with a vertical tab" "setting \"aliases\": \"a\\vb\" $invalid" '{"aliases":{"a\u000bb":"x"}}'
zshrc_fails "aliases: a name with a no-break space (U+00A0)" "setting \"aliases\": \"a\\u00a0b\" $invalid" '{"aliases":{"a\u00a0b":"x"}}'
zshrc_fails "aliases: a name with a control character" "setting \"aliases\": \"a\\x01b\" $invalid" '{"aliases":{"a\u0001b":"x"}}'
zshrc_fails "aliases: a name with a zero-width space" "setting \"aliases\": \"a\\u200bb\" $invalid" '{"aliases":{"a\u200bb":"x"}}'
## every reserved word of zsh (zsh -fc 'print -l ${(k)reswords}'), then [ and [[
reserved="is a zsh reserved word (or [, [[): as an alias it would break the rest of ~/.zshrc"
reswords=(
  '!' '[[' '{' '}' 'case' 'coproc' 'declare' 'do' 'done' 'elif' 'else' 'end' 'esac' 'export' 'fi' 'float' 'for'
  'foreach' 'function' 'if' 'integer' 'local' 'nocorrect' 'readonly' 'repeat' 'select' 'then' 'time' 'typeset' 'until' 'while'
)
for word in "${reswords[@]}" '['; do
  zshrc_fails "aliases: reserved word $word" "setting \"aliases\": \"$word\" $reserved" "{\"aliases\":{\"$word\":\"echo hi\"}}"
done
if command -v zsh >/dev/null; then
  check "the reserved words are the ones of this zsh, plus [" \
    "$(zsh -fc 'print -l ${(k)reswords}' | LC_ALL=C sort | tr '\n' ' ')[ " \
    "$(printf '%s\n' "${reswords[@]}" | LC_ALL=C sort | tr '\n' ' ')[ "
  check "the template lists the same words" "yes" \
    "$(grep -qF '$reserved := list "!" "[[" "{" "}" "case" "coproc" "declare" "do" "done" "elif" "else" "end" "esac" "export" "fi" "float" "for" "foreach" "function" "if" "integer" "local" "nocorrect" "readonly" "repeat" "select" "then" "time" "typeset" "until" "while" "["' "$EXP_SRC/.featureFlags/shell/zsh/general-alias.tmpl" && echo yes || echo no)"
fi
zshrc_fails "aliases: a name with a dot (map key rule)" 'setting "aliases": a map key cannot contain a dot, got "a.b"' '{"aliases":{"a.b":"x"}}'
zshrc_fails "aliases: not a map" 'setting "aliases" must be map (_definitions.featureFlags.shell/zsh.spec.settings.aliases.type map), got list' '{"aliases":["ll"]}'
zshrc_fails "aliases: a command that is not a string" 'setting "aliases" must be a map of string (_definitions.featureFlags.shell/zsh.spec.settings.aliases.items str), got integer at key ll: 1' '{"aliases":{"ll":1}}'
if command -v zsh >/dev/null; then
  ahome="$EXP_DIR/ahome"
  mkdir -p "$ahome"
  ## tools off: the tool aliases have their own cases below
  zshrc --override-data '{"_overrides":{"featureFlags":{"tools/mise":{"value":false},"tools/neovim":{"value":false},"shell/zsh":{"settings":{"aliases":{"c":"","e":"exit 3","ll":"ls -l","q":"print -r -- \"it'"'"'s $HOME\"","a;b":"print semi","gone":""}}}}}}' >"$ahome/.zshrc"
  check "zsh: each alias as set, c empty (not set), gone not set" \
    "'a;b'='print semi'|c: none|e='exit 3'|ll='ls -l'|q='print -r -- \"it'\\''s \$HOME\"'|gone: none|status=0" \
    "$(zsh_run "$ahome" 'for n in "a;b" c e ll q gone; do alias -- $n || print -r -- "$n: none"; done' | tr '\n' '|')"
  check "zsh: the quoted command runs as written, \$HOME expanded when used" "it's $ahome|status=0" \
    "$(zsh_run "$ahome" 'q' | tr '\n' '|')"
  check "zsh: no output, status 0" "status=0" "$(zsh_run "$ahome" ':')"
else
  log "   zsh is not installed: skipped the zsh runs"
fi

log ""
log "-- tools/mise: mise activate zsh (tools-mise.tmpl)"
mise_off="$(flag_override tools/mise '{"value":false}')"
## the lookup of the install script dependencies-mise: PATH first, then these
mise_lookup="for __zrc_mise in \${^path}/mise '/opt/homebrew/bin/mise' '/usr/local/bin/mise' '/home/linuxbrew/.linuxbrew/bin/mise' \"\$HOME\"/'.local/bin/mise' ''; do"
rendered="$(zshrc)"
check_contains "tools/mise on: its section" "$rendered" '### mise (feature flag tools/mise)'
check_contains "tools/mise on: PATH first, then the known locations" "$rendered" "$mise_lookup"
check_contains "tools/mise on: only an executable file" "$rendered" '  [[ -f "$__zrc_mise" && -x "$__zrc_mise" ]] && break'
check_contains "tools/mise on: activates mise" "$rendered" '  eval "$("$__zrc_mise" activate zsh)"'
check "tools/mise on: after PATH, before Cleanup" "### Zsh PATH|### mise (feature flag tools/mise)|### Cleanup|" \
  "$(grep -x -e '### Zsh PATH' -e '### mise (feature flag tools/mise)' -e '### Cleanup' <<<"$rendered" | tr '\n' '|')"
check "tools/mise on: m and mr only when mise was found, after the activation" \
  '  eval "$("$__zrc_mise" activate zsh)"|  alias m="mise"|  alias mr="mise task run"|fi|' \
  "$(sed -n '/^if \[\[ -n "\$__zrc_mise" \]\]; then$/,/^fi$/p' <<<"$rendered" | sed 1d | tr '\n' '|')"
check "tools/mise on: the tools part wins over a settings.aliases key m (renders later)" \
  "alias -- m='other'|  alias m=\"mise\"|" \
  "$(zshrc --override-data "$(setting '{"aliases":{"m":"other"}}')" | grep -E '^ *alias (-- )?m=' | tr '\n' '|')"
check "tools/mise on: no --shims (interactive shells only)" "0" "$(grep -c -e '--shims' <<<"$rendered")"
check "tools/mise off: no mise line" "0" "$(zshrc --override-data "$mise_off" | grep -ci 'mise')"
check "docker/none (tools/mise off there): no mise line" "0" \
  "$(zshrc --override-data "$(profile_override linux/alpine docker none)" | grep -ci 'mise')"
for combination in "darwin machine full" "linux/ubuntu machine lite" "linux/debian docker lite" \
  "linux/alpine docker minimal" "linux/ubuntu actions lite"; do
  # shellcheck disable=SC2086 # split into the three arguments
  check_contains "$combination: the same lookup as the install script" \
    "$(zshrc --override-data "$(profile_override $combination)")" "$mise_lookup"
done
script_lookup="$(grep -F 'cdata/dependencies/helpers/getLocations' "$EXP_SRC/.chezmoiscripts/run_onchange_after_dependencies-mise.sh.tmpl" | sed -e 's/^ *for [a-z_]* in //' -e 's/; do$//')"
check "the lookup comes from the helper the install script uses" "yes" \
  "$(grep -qF "for __zrc_mise in \${^path}/mise $script_lookup ''; do" "$EXP_SRC/.featureFlags/shell/zsh/tools-mise.tmpl" && echo yes || echo no)"

if command -v zsh >/dev/null; then
  ## a fake mise prints what `mise activate zsh` would; a PATH with every command of the usual
  ## directories but mise
  mhome="$EXP_DIR/mhome"
  mbin="$EXP_DIR/nomise"
  fbin="$EXP_DIR/fakemise"
  mkdir -p "$mhome" "$mbin" "$fbin"
  for dir in /usr/local/sbin /usr/local/bin /usr/sbin /usr/bin /sbin /bin; do
    for command in "$dir"/*; do
      [ -e "$command" ] || continue
      name="${command##*/}"
      [ "$name" = mise ] || [ -e "$mbin/$name" ] || ln -s "$command" "$mbin/$name"
    done
  done
  printf '#!/bin/sh\n[ "$1 $2" = "activate zsh" ] && echo "export MISE_SHELL=zsh KDF_FAKE_MISE=\\"$0\\""\n' >"$fbin/mise"
  chmod +x "$fbin/mise"
  zshrc >"$mhome/.zshrc"
  zsh_bin="$(command -v zsh)"
  ## mise_run <path> - interactive zsh with that PATH: the mise it activated, then the status
  mise_run() {
    local status=0
    env -i HOME="$mhome" ZDOTDIR="$mhome" PATH="$1" TERM=dumb "$zsh_bin" -ic 'print -rn -- "${KDF_FAKE_MISE:-none} $+__zrc_mise "' </dev/null 2>&1 || status=$?
    printf 'status=%s' "$status"
  }
  check "mise on PATH: activated, variables removed" "$fbin/mise 0 status=0" "$(mise_run "$fbin:$mbin")"
  ## m_aliases <path> - the aliases m and mr of an interactive zsh with that PATH, then the status
  m_aliases() {
    local status=0
    env -i HOME="$mhome" ZDOTDIR="$mhome" PATH="$1" TERM=dumb "$zsh_bin" -ic 'for n in m mr; do alias -- $n || print -r -- "$n: none"; done' </dev/null 2>&1 || status=$?
    printf 'status=%s' "$status"
  }
  check "mise on PATH: aliases m and mr" "m=mise|mr='mise task run'|status=0" "$(m_aliases "$fbin:$mbin" | tr '\n' '|')"
  ## a mise file that is not executable is skipped (like command -v), silently
  nbin="$EXP_DIR/noexec"
  mkdir -p "$nbin" && cp "$fbin/mise" "$nbin/mise" && chmod -x "$nbin/mise"
  check "a mise on PATH that is not executable: skipped, the next one activated, no output" \
    "$fbin/mise 0 status=0" "$(mise_run "$nbin:$fbin:$mbin")"
  mkdir -p "$mhome/.local/bin" && cp "$fbin/mise" "$mhome/.local/bin/mise"
  check "mise only in ~/.local/bin: activated" "$mhome/.local/bin/mise 0 status=0" "$(mise_run "$mbin")"
  ## the known locations off PATH: the section alone (zsh -f, so ~/.local/bin is not put on PATH
  ## first), with only a fake mise in ~/.local/bin. Where a mise of this machine sits at an
  ## earlier location (Homebrew), that one is activated instead.
  found=""
  for candidate in /opt/homebrew/bin/mise /usr/local/bin/mise /home/linuxbrew/.linuxbrew/bin/mise; do
    [ -z "$found" ] && [ -f "$candidate" ] && [ -x "$candidate" ] && found="$candidate"
  done
  section="$(sed -n '/^### mise (feature flag tools\/mise)$/,/^### H/p' "$mhome/.zshrc")"
  # shellcheck disable=SC2016 # zsh expands it
  known="$(env -i HOME="$mhome" PATH="$mbin" TERM=dumb "$zsh_bin" -fc "$section"$'\n''print -rn -- "$MISE_SHELL|$KDF_FAKE_MISE|$+__zrc_mise"' </dev/null 2>/dev/null)"
  if [ -z "$found" ]; then
    check "mise not on PATH, only in ~/.local/bin: found by the known locations, activated" "zsh|$mhome/.local/bin/mise|0" "$known"
  else
    check "mise not on PATH: found by the known locations ($found here), activated" "zsh||0" "$known"
  fi
  rm "$mhome/.local/bin/mise"
  if [ -z "$found" ]; then
    check "mise not installed: nothing, no output, status 0" "none 0 status=0" "$(mise_run "$mbin")"
    check "mise not installed: no alias m or mr" "m: none|mr: none|status=0" "$(m_aliases "$mbin" | tr '\n' '|')"
  else
    log "   mise not installed: skipped, $found exists here"
  fi
  check "tools/mise off: the fake mise on PATH is not run" "none 0 status=0" \
    "$(zshrc --override-data "$mise_off" >"$mhome/.zshrc" && mise_run "$fbin:$mbin")"
else
  log "   zsh is not installed: skipped the zsh runs"
fi

log ""
log "-- tools/neovim: alias v (tools-neovim.tmpl)"
nvim_off="$(flag_override tools/neovim '{"value":false}')"
rendered="$(zshrc)"
check_contains "tools/neovim on: its section" "$rendered" '### Neovim (feature flag tools/neovim)'
check_contains "tools/neovim on: alias v" "$rendered" 'alias v="nvim"'
check "tools sections in flag name order, after the Zsh alias section and PATH, before Cleanup" \
  "### Zsh alias|### Zsh PATH|### mise (feature flag tools/mise)|### Neovim (feature flag tools/neovim)|### Cleanup|" \
  "$(grep -x -e '### Zsh alias' -e '### Zsh PATH' -e '### mise (feature flag tools/mise)' \
    -e '### Neovim (feature flag tools/neovim)' -e '### Cleanup' <<<"$rendered" | tr '\n' '|')"
check "tools/neovim on, tools/mise off: its section alone" "### Zsh PATH|### Neovim (feature flag tools/neovim)|### Cleanup|" \
  "$(zshrc --override-data "$mise_off" | grep -x -e '### Zsh PATH' -e '### mise (feature flag tools/mise)' \
    -e '### Neovim (feature flag tools/neovim)' -e '### Cleanup' | tr '\n' '|')"
check "tools/neovim off: no neovim line, no alias v" "0" "$(zshrc --override-data "$nvim_off" | grep -ci -e 'neovim' -e 'alias v=')"
check "tools/neovim on: the tools part wins over a settings.aliases key v (renders later)" \
  "alias -- v='vim'|alias v=\"nvim\"|" \
  "$(zshrc --override-data "$(setting '{"aliases":{"v":"vim"}}')" | grep -E '^alias (-- )?v=' | tr '\n' '|')"
check "tools/neovim off: a settings.aliases key v stays" "alias -- v='vim'|" \
  "$(zshrc --override-data '{"_overrides":{"featureFlags":{"tools/neovim":{"value":false},"shell/zsh":{"settings":{"aliases":{"v":"vim"}}}}}}' | grep -E '^alias (-- )?v=' | tr '\n' '|')"
check "the tools blocks of dot_zshrc.tmpl: one explicit if block each, no range" "tools/mise tools/neovim |0" \
  "$(grep -o 'isEnabled" (dict "context" . "flag" "tools/[a-z-]*")' "$EXP_SRC/dot_zshrc.tmpl" | sed 's/.*"\(tools\/[a-z-]*\)")$/\1/' | tr '\n' ' ')|$(grep -c 'range' "$EXP_SRC/dot_zshrc.tmpl")"
if command -v zsh >/dev/null; then
  vhome="$EXP_DIR/vhome"
  mkdir -p "$vhome"
  zshrc --override-data "$mise_off" >"$vhome/.zshrc"
  check "zsh: alias v" "v=nvim|status=0" "$(zsh_run "$vhome" 'alias v' | tr '\n' '|')"
  zshrc --override-data '{"_overrides":{"featureFlags":{"tools/mise":{"value":false},"tools/neovim":{"value":false}}}}' >"$vhome/.zshrc"
  check "zsh, tools/neovim off: no alias v" "none|status=0" "$(zsh_run "$vhome" 'alias v || print none' | tr '\n' '|')"
fi

log ""
log "-- one blank line before Cleanup, with any tools part"
for tools in '"tools/mise":{"value":true},"tools/neovim":{"value":true}' '"tools/mise":{"value":false},"tools/neovim":{"value":true}' \
  '"tools/mise":{"value":true},"tools/neovim":{"value":false}' '"tools/mise":{"value":false},"tools/neovim":{"value":false}'; do
  check "$tools: one blank line before each section" "0" \
    "$(zshrc --override-data "{\"_overrides\":{\"featureFlags\":{$tools}}}" | awk '/^### H[12]/ && p1 == "" && p2 == "" { n++ } { p2 = p1; p1 = $0 } END { print n + 0 }')"
  check "$tools: a blank line before Cleanup" "yes" \
    "$(zshrc --override-data "{\"_overrides\":{\"featureFlags\":{$tools}}}" | awk '/^### Cleanup$/ { print (p2 == "" && p3 != "") ? "yes" : "no" } { p3 = p2; p2 = p1; p1 = $0 }')"
done

log ""
log "-- the rendered file in zsh"
if command -v zsh >/dev/null; then
  zhome="$EXP_DIR/zhome"
  mkdir -p "$zhome"
  ## tools/mise off: a mise of this machine would change PATH (its section above covers it)
  zshrc --override-data '{"_overrides":{"featureFlags":{"tools/mise":{"value":false},"shell/zsh":{"settings":{"history.size":2000,"keymap":"vi","paths":["/opt/kdf-first","/opt/kdf-second"]}}}}}' >"$zhome/.zshrc"
  check "zsh -n" "status=0" "$(zsh -n "$zhome/.zshrc" 2>&1 && echo status=0)"
  check "zsh -ic exit: no output, status 0" "status=0" "$(zsh_run "$zhome" exit)"
  check "settings reach the shell" "2000 /opt/kdf-first /opt/kdf-second bindkey -A viins main status=0" \
    "$(zsh_run "$zhome" 'print -rn -- "$HISTSIZE ${path[1]} ${path[2]} $(bindkey -lL main) "')"
  check "helpers are removed, compinit ran" "0 1 status=0" \
    "$(zsh_run "$zhome" 'print -rn -- "$+functions[__zrc_path_prepend] $+functions[compdef] "')"
  zshrc --override-data '{"_overrides":{"featureFlags":{"tools/mise":{"value":false},"shell/zsh":{"settings":{"debug.trace":"enable","debug.profile":"enable"}}}}}' >"$zhome/.zshrc"
  output="$(zsh_run "$zhome" exit)"
  check "debug enable: zsh traces and prints the zprof report, status 0" "yes yes status=0" \
    "$(grep -q '^+' <<<"$output" && echo yes || echo no) $(grep -q 'calls.*time' <<<"$output" && echo yes || echo no) ${output##*$'\n'}"
else
  log "   zsh is not installed: skipped"
fi

log ""
log "-- flag off: abortEmpty, no file (chezmoi removes an existing one)"
check "flag off: .chezmoiignore does not list .zshrc (abortEmpty)" "0" "$(grep -cxF '.zshrc' "$EXP_SRC/.chezmoiignore")"
check "flag off: renders empty (abortEmpty)" "0" "$(zshrc --override-data "$off" | wc -c | tr -d ' ')"
log ""
if [ ! -e "$MARKER" ]; then
  log "-- apply path: skipped, $MARKER is missing (run this in the sandbox)"
  finish
fi

log "-- apply path ($MARKER exists)"
init_detected >/dev/null
run apply --force --override-data "$off" >/dev/null
check "flag off: apply does not write it" "no" "$([ -e "$EXP_DIR/dst/.zshrc" ] && echo yes || echo no)"

check "flag on: managed" ".zshrc" "$(run managed | grep -x '.zshrc')"
run apply --force >/dev/null
check "flag on: apply writes it" "yes" "$([ -s "$EXP_DIR/dst/.zshrc" ] && echo yes || echo no)"
check "applied file is the rendered template" "same" \
  "$(zshrc | cmp -s - "$EXP_DIR/dst/.zshrc" && echo same || echo different)"
check "applied file: zsh -n" "status=0" "$(zsh -n "$EXP_DIR/dst/.zshrc" 2>&1 && echo status=0)"
check "applied file: zsh -ic exit, no output, status 0" "status=0" "$(zsh_run "$EXP_DIR/dst" exit)"
check "flag off later: apply removes the file (abortEmpty)" "no" \
  "$(run apply --force --override-data "$off" >/dev/null && [ -e "$EXP_DIR/dst/.zshrc" ] && echo yes || echo no)"

finish
