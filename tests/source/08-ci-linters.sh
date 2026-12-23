#!/usr/bin/env bash

## CI and linters: what .github/workflows/main.yaml must keep (triggers, the apply without
## --purge-binary and the `chezmoi verify` after it in both jobs, the MegaLinter job), that
## .mega-linter.yml enables exactly the four linters, that .mise/config.toml pins the versions of
## the same MegaLinter release, the mise layout (tasks as *.sh files in .mise/tasks/, shared code
## in .mise/lib/, no scripts/), and how the linters tasks (`mise run linters`, .mise/lib/linters.sh)
## pick files and report a failure. The linters are replaced by stubs: no linter needs to be
## installed.

# shellcheck disable=SC2016 # workflow text in single quotes is meant literally
# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "08 CI and linters"

workflow="$REPO/.github/workflows/main.yaml"
megalinter="$REPO/.mega-linter.yml"
mise_config="$REPO/.mise/config.toml"
tasks_dir="$REPO/.mise/tasks"

## job <name> - the lines of one job of the workflow (from `  <name>:` to the next job)
job() {
  awk -v job="  $1:" '
    $0 == job { on = 1; next }
    on && /^  [a-z][a-z0-9_-]*:$/ { exit }
    on { print }
  ' "$workflow"
}
## block <key> <file> - the lines indented below a top-level key
block() {
  awk -v key="$1:" '
    $0 == key { on = 1; next }
    on && /^[^ #]/ { exit }
    on { print }
  ' "$2"
}
one_line() { tr '\n' ' ' | sed 's/ *$//'; }

log ""
log "-- triggers"
check "pull_request only into main and feat/v2-redesign" \
  "pull_request: branches: - main - feat/v2-redesign" \
  "$(block on "$workflow" | grep -v '^ *##' | sed -n '/pull_request:/,/push:/p' | sed '$d' | xargs)"
check "push to main and feat/v2-redesign" \
  "push: branches: - main - feat/v2-redesign" \
  "$(block on "$workflow" | grep -v '^ *##' | sed -n '/push:/,$p' | xargs)"
check "no workflow_dispatch" "" "$(grep -n 'workflow_dispatch' "$workflow")"

log ""
log "-- jobs lite and full"
check "job names" "lite full lint" "$(block jobs "$workflow" | sed -n 's/^  \([a-z][a-z0-9_-]*\):$/\1/p' | one_line)"
check "no --purge-binary" "" "$(grep -n -- '--purge-binary' "$workflow")"
for name in lite full; do
  steps="$(job "$name" | sed -n 's/^      - \(name: \)\{0,1\}//p' | one_line)"
  ## the apply, then the byte comparison (an anchor in lite, its alias in full), then kdf-verify.sh
  check "$name: apply, chezmoi verify, kdf-verify.sh in that order" "yes" \
    "$([[ "$steps" == *"Apply chezmoi config "[\&*]"verify-managed"*"Verify dotfiles" ]] && echo yes || echo "no: $steps")"
  check "$name: apply passes --source and --force" "2" \
    "$(job "$name" | sed -n '/chezmoi init --apply/,/--source/p' | grep -c -e '--force' -e '--source "$GITHUB_WORKSPACE"')"
done
check "the verify step runs chezmoi verify on the same source, scripts left out" \
  'run: chezmoi verify --exclude scripts --source "$GITHUB_WORKSPACE"' \
  "$(job lite | sed -n '/&verify-managed/,/run:/p' | grep 'run:' | sed 's/^ *//')"
check "lite applies the default variant, full the variant full" "0 1" \
  "$(job lite | grep -c 'variant=full') $(job full | grep -c 'variant=full')"
## expect <job> - the KDF_VERIFY_EXPECT_* values of a job, in file order
expect() { job "$1" | sed -n 's/^ *KDF_VERIFY_EXPECT_\([A-Z_]*\): \(.*\)$/\1=\2/p' | one_line; }
check "lite: kdf-verify.sh expects linux/ubuntu, actions, lite" \
  "PLATFORM=linux/ubuntu PROFILE_NAME=actions PROFILE_VARIANT=lite" "$(expect lite)"
check "full: kdf-verify.sh expects linux/ubuntu, actions, full" \
  "PLATFORM=linux/ubuntu PROFILE_NAME=actions PROFILE_VARIANT=full" "$(expect full)"
check "no step or job may fail without failing the run (continue-on-error)" "" \
  "$(grep -n 'continue-on-error' "$workflow")"

log ""
log "-- job lint"
uses="$(job lint | sed -n 's/^ *uses: //p')"
check "runs the MegaLinter flavor documentation, pinned to a commit and its tag" "yes" \
  "$([[ "$uses" =~ ^oxsecurity/megalinter/flavors/documentation@[0-9a-f]{40}\ \ \#\ v[0-9]+\.[0-9]+\.[0-9]+$ ]] && echo yes || echo "no: $uses")"
tag="${uses##*# }"
check "no condition on the event" "" "$(job lint | grep -E '^    if:')"
check "steps: the pin check, then MegaLinter" \
  "Set up repository Check MegaLinter pins Lint" \
  "$(job lint | sed -n 's/^      - \(name: \)\{0,1\}//p' | sed 's/^\*checkout$/Set up repository/' | one_line)"
check "the pin check runs the task file directly (no mise on the runner)" "run: .mise/tasks/linters/pins.sh" \
  "$(job lint | sed -n '/name: Check MegaLinter pins/,/run:/p' | grep 'run:' | sed 's/^ *//')"
check "no step of the lint job has a condition" "" "$(job lint | grep -E '^        if:')"
## MegaLinter is configured only in .mega-linter.yml: it also reads its settings from the
## environment (FILTER_REGEX_EXCLUDE, DISABLE_ERRORS, VALIDATE_ALL_CODEBASE, MEGALINTER_CONFIG,
## ...), so the workflow may give the lint job no environment except the allow-list below, at
## workflow, job or step level, and no `with:` (the action has no inputs; `entrypoint` / `args`
## of a docker action would change the run)
lint_env_allowed=""
## key_re <name> - an extended regex for a YAML key <name> at the start of a (trimmed) line, in
## any spelling YAML accepts: plain, "quoted" or 'quoted', spaces before the colon, after `- `
key_re() { printf '^(- +)?("%s"|\x27%s\x27|%s) *:( |$)' "$1" "$1" "$1"; }
## env_keys - the keys of every `env:` block in the text on stdin, one per line, without quotes;
## a flow map (`env: {...}`) or a value (`env: ${{ ... }}`) prints `<inline env>`
env_keys() {
  awk -v env_re="$(key_re env)" '
    /^ *(#|$)/ { next }
    {
      match($0, /^ */); indent = RLENGTH; line = substr($0, indent + 1)
      if (on && indent <= env_indent) on = 0
      if (on) {
        if (key_indent < 0) key_indent = indent
        if (indent == key_indent) { sub(/ *:.*/, "", line); gsub(/["\047]/, "", line); print line }
        next
      }
      if (line ~ env_re) {
        rest = line; sub(/^[^:]*: */, "", rest)
        if (rest != "") { print "<inline env>"; next }
        match(line, /^(- +)?/); on = 1; env_indent = indent + RLENGTH; key_indent = -1
      }
    }
  '
}
## top_level <file> - the top-level blocks of a workflow file (each key with the lines below it)
## whose key is <key> in any spelling
top_level() {
  awk -v re="$(key_re "$2")" '
    /^[^ #]/ { on = ($0 ~ re) }
    on { print }
  ' "$1"
}
## not_allowed - the lines on stdin that are not in $lint_env_allowed
not_allowed() {
  local key
  while IFS= read -r key; do
    [[ " $lint_env_allowed " == *" $key "* ]] || printf '%s\n' "$key"
  done
}
check "no workflow-level env (it reaches the lint job)" "" \
  "$(top_level "$workflow" env | env_keys | not_allowed | one_line)"
check "no env on the lint job or its steps, except the allow-list" "" \
  "$(job lint | env_keys | not_allowed | one_line)"
check "no with: in the lint job (MegaLinter has no inputs)" "" \
  "$(job lint | sed 's/^ *//' | grep -nE "$(key_re with)")"
## $GITHUB_ENV carries over to the later steps of the same job only: the lint job and the pin
## script it runs must not touch it; lite and full may
check "nothing in the lint job or the pin script writes \$GITHUB_ENV (it would set env for MegaLinter)" "" \
  "$(job lint | grep -n 'GITHUB_ENV'; grep -n 'GITHUB_ENV' "$tasks_dir/linters/pins.sh")"
check ".mega-linter.yml enables exactly the four linters" \
  "- ACTION_ACTIONLINT - BASH_SHELLCHECK - YAML_YAMLLINT - MARKDOWN_MARKDOWNLINT" \
  "$(block ENABLE_LINTERS "$megalinter" | grep '^  - ' | xargs)"
check ".mega-linter.yml disables no linter (opt-in only)" "" \
  "$(grep -E '^(DISABLE|DISABLE_LINTERS|ENABLE):' "$megalinter")"
## every setting, exactly: an added FILTER_REGEX_EXCLUDE, a linter ARGUMENTS or CONFIG_FILE, or
## VALIDATE_ALL_CODEBASE: false could quietly lint fewer files or nothing
check ".mega-linter.yml: exactly these settings (a new one needs this test)" \
  "ENABLE_LINTERS: - ACTION_ACTIONLINT - BASH_SHELLCHECK - YAML_YAMLLINT - MARKDOWN_MARKDOWNLINT MARKDOWN_MARKDOWNLINT_CONFIG_FILE: .markdownlint.yaml VALIDATE_ALL_CODEBASE: true IGNORE_GITIGNORED_FILES: true FORMATTERS_DISABLE_ERRORS: false APPLY_FIXES: none GITHUB_COMMENT_REPORTER: false GITHUB_STATUS_REPORTER: false EMAIL_REPORTER: false FILEIO_REPORTER: false CONFIG_REPORTER: false FLAVOR_SUGGESTIONS: false PRINT_ALPACA: false SHOW_ELAPSED_TIME: true" \
  "$(grep -v -e '^ *##' -e '^ *$' "$megalinter" | sed 's/^ *//' | one_line)"
## a linter error must fail the job: no DISABLE_ERRORS (global or per linter), and formatter
## errors (markdownlint) count as errors
check ".mega-linter.yml: the only *DISABLE_ERRORS* setting is FORMATTERS_DISABLE_ERRORS: false" \
  "FORMATTERS_DISABLE_ERRORS: false" "$(grep 'DISABLE_ERRORS' "$megalinter" | grep -v '^ *##')"
check ".mega-linter.yml points markdownlint at .markdownlint.yaml" \
  "MARKDOWN_MARKDOWNLINT_CONFIG_FILE: .markdownlint.yaml" \
  "$(grep '^MARKDOWN_MARKDOWNLINT_CONFIG_FILE:' "$megalinter")"
check ".mega-linter.yml keeps the default LINTER_RULES_PATH (.github/linters)" "" \
  "$(grep -v '^ *##' "$megalinter" | grep -n 'RULES_PATH')"
## MegaLinter reads a config at the repository root before the one in .github/linters
check "no linter config at the repository root (it would win over .github/linters)" "" \
  "$(cd "$REPO" && ls -d .yamllint* .markdownlint.* .markdownlintrc .shellcheckrc 2>/dev/null)"
for file in .github/linters/.yamllint.yml .github/linters/.markdownlint.yaml .markdownlintignore; do
  check "config file $file exists" "yes" "$([ -s "$REPO/$file" ] && echo yes || echo no)"
done

log ""
log "-- .mise/config.toml pins the linters of the same MegaLinter release"
check "the image named in .mise/config.toml has the tag of the action ($tag)" \
  "megalinter-documentation:$tag" \
  "$(grep -o 'megalinter-documentation:v[0-9.]*' "$mise_config")"
check "megalinter release named in .mise/config.toml" "megalinter $tag" \
  "$(grep -o 'megalinter v[0-9.]*' "$mise_config")"
for tool in actionlint shellcheck '"pypi:yamllint"' '"npm:markdownlint-cli"'; do
  check "pinned: $tool" "yes" \
    "$(grep -Eq "^$tool +=  *\"[0-9]+\.[0-9]+\.[0-9]+\"$" "$mise_config" && echo yes || echo no)"
done

log ""
log "-- mise: .mise/config.toml and file tasks in .mise/tasks/, no root mise.toml"
check "no mise.toml at the repository root (the config is .mise/config.toml)" "no" \
  "$([ -e "$REPO/mise.toml" ] && echo yes || echo no)"
check "no other mise config at the root (.mise.toml, mise.local.toml)" "" \
  "$(cd "$REPO" && ls -d .mise.toml mise.local.toml .mise.local.toml 2>/dev/null)"
check ".mise/config.toml defines no task (tasks are files in .mise/tasks/)" "" \
  "$(grep -n '^\[tasks' "$mise_config")"
tasks=(sandbox/start.sh sandbox/stop.sh linters/_default.sh linters/pins.sh linters/actionlint.sh
  linters/shellcheck.sh linters/yamllint.sh linters/markdownlint.sh)
check "exactly these task files" "$(printf '%s\n' "${tasks[@]}" | LC_ALL=C sort | one_line)" \
  "$(cd "$tasks_dir" && find . -type f | sed 's|^\./||' | LC_ALL=C sort | one_line)"
check "task files are executable" "yes" "$(
  for f in "${tasks[@]}"; do [ -x "$tasks_dir/$f" ] || echo "no: $f"; done | grep . || echo yes
)"
check "task files have a mise description" "yes" "$(
  for f in "${tasks[@]}"; do grep -q '^#MISE description=' "$tasks_dir/$f" || echo "no: $f"; done | grep . || echo yes
)"
check "libraries in .mise/lib: linters.sh, sandbox.sh, sourced (not executable)" \
  "linters.sh sandbox.sh" \
  "$(cd "$REPO/.mise/lib" && for f in *; do [ -x "$f" ] || printf '%s\n' "$f"; done | one_line)"
## sources <task file> - the library a task sources
sources() { sed -n 's|^source "$(dirname "$0")/../../lib/\(.*\)"$|\1|p' "$tasks_dir/$1"; }
check "linters tasks source .mise/lib/linters.sh" "linters.sh linters.sh linters.sh linters.sh linters.sh" \
  "$(for t in _default actionlint shellcheck yamllint markdownlint; do sources "linters/$t.sh"; done | one_line)"
check "sandbox tasks source .mise/lib/sandbox.sh" "sandbox.sh sandbox.sh" \
  "$( (sources sandbox/start.sh; sources sandbox/stop.sh) | one_line)"
check "task linters runs linters_main with every argument" 'linters_main "$@"' \
  "$(grep '^linters_main' "$tasks_dir/linters/_default.sh")"
for t in actionlint shellcheck yamllint markdownlint; do
  check "task linters:$t runs only $t" "linters_main $t" "$(grep '^linters_main' "$tasks_dir/linters/$t.sh")"
done
check "no scripts/ or sandbox/ directory (tasks hold the code)" "" \
  "$(cd "$REPO" && ls -d scripts sandbox 2>/dev/null)"
## the list mise prints, when mise is installed (not on the CI runner or in the sandbox images)
if command -v mise >/dev/null 2>&1 && (cd "$REPO" && mise --version) >/dev/null 2>&1; then
  listed="$(cd "$REPO" && MISE_TRUSTED_CONFIG_PATHS="$REPO" mise tasks ls --no-header 2>/dev/null |
    awk '{ print $1 }' | grep -E '^(sandbox|linters)(:|$)' | LC_ALL=C sort | one_line)"
  check "mise tasks lists every task" \
    "linters linters:actionlint linters:markdownlint linters:pins linters:shellcheck linters:yamllint sandbox:start sandbox:stop" \
    "$listed"
else
  log "  SKIP  mise tasks: mise is not on PATH"
fi

log ""
log "-- .github/linters/.yamllint.yml encodes the YAML rules of AGENTS.md"
## flatten <file> - one line per scalar of a simple block YAML file: <path>=<value>, list items as
## <path>[]=<value>; comments and blank lines skipped
flatten() {
  awk '
    /^ *(#|$)/ { next }
    {
      match($0, /^ */); indent = RLENGTH; line = substr($0, indent + 1)
      while (depth > 0 && indents[depth] >= indent) depth--
      if (line ~ /^- /) { print path(depth) "[]=" substr(line, 3); next }
      key = line; sub(/:.*/, "", key); value = line; sub(/^[^:]*: */, "", value)
      if (value == "") { depth++; indents[depth] = indent; keys[depth] = key; next }
      print path(depth) (depth ? "." : "") key "=" value
    }
    function path(d,   p, i) { p = ""; for (i = 1; i <= d; i++) p = p (i > 1 ? "." : "") keys[i]; return p }
  ' "$1"
}
check "yamllint config: exactly these rules (a changed rule needs this test and AGENTS.md)" \
  "extends=default rules.braces.forbid=non-empty rules.brackets.forbid=false rules.line-length.max=100 rules.comments-indentation.level=error rules.comments.level=error rules.document-start=disable rules.truthy.level=error rules.truthy.allowed-values[]=\"true\" rules.truthy.allowed-values[]=\"false\" rules.truthy.check-keys=false" \
  "$(flatten "$REPO/.github/linters/.yamllint.yml" | one_line)"
## from the repository, so a mise shim finds the version .mise/config.toml pins
if (cd "$REPO" && yamllint --version) >/dev/null 2>&1; then
  ## yamllint_ok <yaml> - "ok" when yamllint accepts the text with the repository config
  yamllint_ok() {
    printf '%s\n' "$1" >"$EXP_DIR/case.yaml"
    (cd "$REPO" && yamllint --config-file .github/linters/.yamllint.yml "$EXP_DIR/case.yaml") >/dev/null 2>&1 &&
      echo ok || echo rejected
  }
  ## 100 columns: "key: " and 95 characters
  long="key: $(printf 'x%.0s' $(seq 1 95))"
  check "yamllint: a flow map is rejected" "rejected" "$(yamllint_ok 'a: {b: 1}')"
  check "yamllint: the empty map {} is accepted" "ok" "$(yamllint_ok 'a: {}')"
  check "yamllint: a short flow list is accepted" "ok" "$(yamllint_ok 'a: [b, c]')"
  check "yamllint: 101 columns are rejected" "rejected" "$(yamllint_ok "${long}x")"
  check "yamllint: 100 columns are accepted" "ok" "$(yamllint_ok "$long")"
  check "yamllint: a comment at another indent than its field is rejected" "rejected" \
    "$(yamllint_ok $'a:\n  b: 1\n    ## comment\n  c: 2')"
  check "yamllint: a comment above its field, at its indent, is accepted" "ok" \
    "$(yamllint_ok $'a:\n  ## comment\n  b: 1')"
  check "yamllint: a comment one space after content is rejected" "rejected" "$(yamllint_ok 'a: 1 ## x')"
  check "yamllint: yes as a value is rejected" "rejected" "$(yamllint_ok 'a: yes')"
  check "yamllint: no --- needed; on: is a key" "ok" "$(yamllint_ok $'on:\n  push: true')"
else
  log "  SKIP  yamllint rules on sample files: yamllint is not on PATH (mise run linters installs it)"
fi

log ""
log "-- linters tasks (.mise/lib/linters.sh) with stub linters"
## a copy of the repository files the tasks read, as a git repository with a few files
repo="$EXP_DIR/repo"
mkdir -p "$repo/.mise/tasks" "$repo/.mise/lib" "$repo/.github/workflows" "$repo/docs" "$repo/bin" \
  "$repo/home"
cp "$REPO/.mise/lib/linters.sh" "$repo/.mise/lib/"
cp -R "$tasks_dir/linters" "$repo/.mise/tasks/"
printf 'on: push\n' >"$repo/.github/workflows/ci.yaml"
printf 'a: 1\n' >"$repo/docs/data.yml"
printf '# Title\n' >"$repo/README.md"
printf '#!/usr/bin/env bash\n' >"$repo/bin/tool"
printf '#!/bin/sh\n' >"$repo/bin/other"
printf 'echo\n' >"$repo/lib.sh"
printf '#!/usr/bin/env bash\n{{ .x }}\n' >"$repo/home/run.sh.tmpl"
printf 'a: {{ .x }}\n' >"$repo/home/data.yaml.tmpl"
printf 'ignored.sh\n' >"$repo/.gitignore"
printf 'echo\n' >"$repo/ignored.sh"
git -C "$repo" init -q
git -C "$repo" add .
printf 'echo\n' >"$repo/new.sh"

## stubs: each records its arguments and exits with STUB_FAIL_<name> (default 0)
stubs="$EXP_DIR/stubs"
mkdir -p "$stubs"
for tool in actionlint shellcheck yamllint markdownlint; do
  cat >"$stubs/$tool" <<EOF
#!/usr/bin/env bash
printf '%s\n' "\$*" >"$EXP_DIR/args.$tool"
exit "\${STUB_FAIL_$tool:-0}"
EOF
  chmod +x "$stubs/$tool"
done
## lint [env...] -- [args...] - run the copied task linters with the stubs first on PATH; prints the
## status
lint() {
  local envs=() rc=0
  while [ "$1" != "--" ]; do envs+=("$1") && shift; done
  shift
  rm -f "$EXP_DIR"/args.*
  env ${envs[@]+"${envs[@]}"} PATH="$stubs:$PATH" bash "$repo/.mise/tasks/linters/_default.sh" "$@" \
    >/dev/null 2>"$EXP_DIR/stderr" || rc=$?
  printf '%s' "$rc"
}
args() { cat "$EXP_DIR/args.$1" 2>/dev/null || echo "(not run)"; }

check "all pass: status 0" "0" "$(lint --)"
check "all: each of the four ran" "actionlint markdownlint shellcheck yamllint" \
  "$(for f in "$EXP_DIR"/args.*; do printf '%s\n' "${f##*/args.}"; done | one_line)"
check "actionlint: the workflow files" ".github/workflows/ci.yaml" "$(args actionlint)"
check "shellcheck: *.sh (the task files too), new files; not a bash file without extension, *.tmpl or ignored" \
  "--external-sources .mise/lib/linters.sh .mise/tasks/linters/_default.sh .mise/tasks/linters/actionlint.sh .mise/tasks/linters/markdownlint.sh .mise/tasks/linters/pins.sh .mise/tasks/linters/shellcheck.sh .mise/tasks/linters/yamllint.sh lib.sh new.sh" "$(args shellcheck | tr ' ' '\n' | LC_ALL=C sort | one_line)"
check "yamllint: *.yml and *.yaml with .github/linters/.yamllint.yml, not *.tmpl" \
  "--config-file .github/linters/.yamllint.yml .github/workflows/ci.yaml docs/data.yml" "$(args yamllint)"
check "markdownlint: *.md with .github/linters/.markdownlint.yaml" \
  "--config .github/linters/.markdownlint.yaml README.md" "$(args markdownlint)"
check "one linter fails: status 1" "1" "$(lint STUB_FAIL_yamllint=1 --)"
check "one linter fails: the others still run" "yes" \
  "$([ -f "$EXP_DIR/args.markdownlint" ] && [ -f "$EXP_DIR/args.actionlint" ] && echo yes || echo no)"
check "one linter fails: named in the summary" "## failed: yamllint" "$(tail -1 "$EXP_DIR/stderr")"
check "one linter by name: only that one runs" "0 (not run)" \
  "$(lint -- shellcheck) $(args yamllint)"
check "unknown linter: status 2, nothing runs" "2 (not run)" "$(lint -- eslint) $(args actionlint)"

## each task file as mise starts it (`mise run linters`, `mise run linters:<name>`)
## task <file> - run a copied task file (without .sh) with the stubs first on PATH; prints the status
task() {
  local rc=0
  rm -f "$EXP_DIR"/args.*
  PATH="$stubs:$PATH" "$repo/.mise/tasks/$1.sh" >/dev/null 2>"$EXP_DIR/stderr" || rc=$?
  printf '%s' "$rc"
}
ran() { for f in "$EXP_DIR"/args.*; do [ -e "$f" ] && printf '%s\n' "${f##*/args.}"; done | one_line; }
check "task linters: status 0, all four ran" "0 actionlint markdownlint shellcheck yamllint" \
  "$(task linters/_default) $(ran)"
check "task linters: fails when one linter fails" "1" \
  "$(STUB_FAIL_markdownlint=1 task linters/_default)"
for linter in actionlint shellcheck yamllint markdownlint; do
  check "task linters:$linter: status 0, only $linter ran" "0 $linter" \
    "$(task "linters/$linter") $(ran)"
done

log ""
log "-- task linters:pins (.mise/tasks/linters/pins.sh) with stub git, curl and docker"
## the CI step needs GitHub and docker; here stubs answer from STUB_* variables, by default what
## the real ones answer for the pins of the repository (every pin agrees)
pins="$EXP_DIR/pins"
mkdir -p "$pins/.mise/tasks/linters" "$pins/.github/workflows" "$pins/stubs"
cp "$tasks_dir/linters/pins.sh" "$pins/.mise/tasks/linters/"
cp "$workflow" "$pins/.github/workflows/"
cp "$mise_config" "$pins/.mise/config.toml"
sha="$(sed -n 's|^ *uses: oxsecurity/megalinter/flavors/documentation@\([0-9a-f]*\) .*|\1|p' "$workflow")"
image="$(grep -o 'ghcr\.io/oxsecurity/megalinter-documentation:v[0-9.]*' "$mise_config")"
## pinned <tool key> - the version .mise/config.toml pins
pinned() { sed -n "s/^\"\{0,1\}$1\"\{0,1\} *= *\"\([^\"]*\)\"$/\1/p" "$mise_config"; }
## git ls-remote <url> refs/tags/<tag> refs/tags/<tag>^{}
cat >"$pins/stubs/git" <<'STUB'
#!/usr/bin/env bash
[ -z "${STUB_EXIT_git:-}" ] || exit "$STUB_EXIT_git"
printf '%s\t%s\n' "$STUB_TAG_SHA" "$3"
[ -z "${STUB_PEELED_SHA:-}" ] || printf '%s\t%s\n' "$STUB_PEELED_SHA" "$4"
STUB
cat >"$pins/stubs/curl" <<'STUB'
#!/usr/bin/env bash
[ -z "${STUB_EXIT_curl:-}" ] || exit "$STUB_EXIT_curl"
printf 'runs:\n  using: "docker"\n  image: "docker://%s"\n' "$STUB_IMAGE"
STUB
cat >"$pins/stubs/docker" <<'STUB'
#!/usr/bin/env bash
[ -z "${STUB_EXIT_docker:-}" ] || exit "$STUB_EXIT_docker"
printf '%s\nbuilt with go\nShellCheck - shell script analysis tool\nversion: %s\nlicense: GPL\nyamllint %s\n%s\n' \
  "$STUB_ACTIONLINT" "$STUB_SHELLCHECK" "$STUB_YAMLLINT" "$STUB_MARKDOWNLINT"
STUB
chmod +x "$pins/stubs/"*
## pins_check [VAR=value...] [-- args...] - run the copied task with the stubs; prints the status
pins_check() {
  local envs=() rc=0
  while [ "$#" -gt 0 ] && [ "$1" != "--" ]; do envs+=("$1") && shift; done
  [ "$#" -eq 0 ] || shift
  env PATH="$pins/stubs:$PATH" STUB_TAG_SHA="$sha" STUB_IMAGE="$image" \
    STUB_ACTIONLINT="$(pinned actionlint)" STUB_SHELLCHECK="$(pinned shellcheck)" \
    STUB_YAMLLINT="$(pinned pypi:yamllint)" STUB_MARKDOWNLINT="$(pinned npm:markdownlint-cli)" \
    ${envs[@]+"${envs[@]}"} bash "$pins/.mise/tasks/linters/pins.sh" "$@" \
    >"$EXP_DIR/pins.out" 2>&1 || rc=$?
  printf '%s' "$rc"
}
other_sha="0123456789abcdef0123456789abcdef01234567"
check "every pin agrees: status 0" "0" "$(pins_check)"
check "annotated tag: the peeled commit counts" "0" \
  "$(pins_check STUB_TAG_SHA="$other_sha" STUB_PEELED_SHA="$sha")"
check "the commit is not the commit of its tag: status 1" "1" \
  "$(pins_check STUB_TAG_SHA="$other_sha")"
check "the commit is not the commit of its tag: named" "yes" \
  "$(grep -q '^FAIL  action commit is the commit of' "$EXP_DIR/pins.out" && echo yes || echo no)"
check "the action runs another image than .mise/config.toml names: status 1" "1" \
  "$(pins_check STUB_IMAGE="${image%:*}:v0.0.1")"
for tool in ACTIONLINT SHELLCHECK YAMLLINT MARKDOWNLINT; do
  check "the image has another $tool than .mise/config.toml pins: status 1" "1" \
    "$(pins_check "STUB_$tool=0.0.1")"
done
check "an argument: status 2" "2" "$(pins_check -- x)"
## a network or docker error fails closed with the documented status, not the tool's own
check "git ls-remote fails (exit 128): status 2" "2" "$(pins_check STUB_EXIT_git=128)"
check "curl fails (exit 22): status 2" "2" "$(pins_check STUB_EXIT_curl=22)"
check "docker run fails (exit 125): status 2" "2" "$(pins_check STUB_EXIT_docker=125)"
check "the action names no image: status 2" "2" "$(pins_check STUB_IMAGE=)"

finish
