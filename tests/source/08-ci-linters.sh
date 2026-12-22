#!/usr/bin/env bash

## CI and linters: what .github/workflows/main.yaml must keep (triggers, the apply without
## --purge-binary and the `chezmoi verify` after it in both jobs, the MegaLinter job), that
## .mega-linter.yml enables exactly the four linters, that mise.toml pins the versions of the same
## MegaLinter release, and how scripts/linters.sh (`mise run linters`) picks files and reports a
## failure. The linters are replaced by stubs: no linter needs to be installed.

# shellcheck disable=SC2016 # workflow text in single quotes is meant literally
# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "08 CI and linters"

workflow="$REPO/.github/workflows/main.yaml"
megalinter="$REPO/.mega-linter.yml"
mise_toml="$REPO/mise.toml"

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
check "the verify step runs chezmoi verify on the same source" \
  'run: chezmoi verify --source "$GITHUB_WORKSPACE"' \
  "$(job lite | sed -n '/&verify-managed/,/run:/p' | grep 'run:' | sed 's/^ *//')"
check "lite applies the default variant, full the variant full" "0 1" \
  "$(job lite | grep -c 'variant=full') $(job full | grep -c 'variant=full')"

log ""
log "-- job lint"
uses="$(job lint | sed -n 's/^ *uses: //p')"
check "runs the MegaLinter flavor documentation, pinned to a commit and its tag" "yes" \
  "$([[ "$uses" =~ ^oxsecurity/megalinter/flavors/documentation@[0-9a-f]{40}\ \ \#\ v[0-9]+\.[0-9]+\.[0-9]+$ ]] && echo yes || echo "no: $uses")"
tag="${uses##*# }"
check "no condition on the event" "" "$(job lint | grep -E '^    if:')"
check ".mega-linter.yml enables exactly the four linters" \
  "- ACTION_ACTIONLINT - BASH_SHELLCHECK - YAML_YAMLLINT - MARKDOWN_MARKDOWNLINT" \
  "$(block ENABLE_LINTERS "$megalinter" | grep '^  - ' | xargs)"
check ".mega-linter.yml disables no linter (opt-in only)" "" \
  "$(grep -E '^(DISABLE|DISABLE_LINTERS|ENABLE):' "$megalinter")"
check ".mega-linter.yml points markdownlint at .markdownlint.yaml" \
  "MARKDOWN_MARKDOWNLINT_CONFIG_FILE: .markdownlint.yaml" \
  "$(grep '^MARKDOWN_MARKDOWNLINT_CONFIG_FILE:' "$megalinter")"
for file in .yamllint.yml .markdownlint.yaml .markdownlintignore; do
  check "config file $file exists" "yes" "$([ -s "$REPO/$file" ] && echo yes || echo no)"
done

log ""
log "-- mise.toml pins the linters of the same MegaLinter release"
check "the image named in mise.toml has the tag of the action ($tag)" \
  "megalinter-documentation:$tag" \
  "$(grep -o 'megalinter-documentation:v[0-9.]*' "$mise_toml")"
check "megalinter release named in mise.toml" "megalinter $tag" \
  "$(grep -o 'megalinter v[0-9.]*' "$mise_toml")"
for tool in actionlint shellcheck '"pypi:yamllint"' '"npm:markdownlint-cli"'; do
  check "pinned: $tool" "yes" \
    "$(grep -Eq "^$tool +=  *\"[0-9]+\.[0-9]+\.[0-9]+\"$" "$mise_toml" && echo yes || echo no)"
done
for task in linters linters:actionlint linters:shellcheck linters:yamllint linters:markdownlint; do
  check "task $task runs scripts/linters.sh" "yes" \
    "$(grep -q '^run = "scripts/linters.sh' < <(grep -A2 -F -e "[tasks.$task]" -e "[tasks.\"$task\"]" "$mise_toml") &&
      echo yes || echo no)"
done

log ""
log "-- scripts/linters.sh with stub linters"
## a copy of the repository files the script reads, as a git repository with a few files
repo="$EXP_DIR/repo"
mkdir -p "$repo/scripts" "$repo/.github/workflows" "$repo/docs" "$repo/bin" "$repo/home"
cp "$REPO/scripts/linters.sh" "$repo/scripts/"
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
## lint [env...] -- [args...] - run the copied script with the stubs first on PATH; prints the status
lint() {
  local envs=() rc=0
  while [ "$1" != "--" ]; do envs+=("$1") && shift; done
  shift
  rm -f "$EXP_DIR"/args.*
  env ${envs[@]+"${envs[@]}"} PATH="$stubs:$PATH" bash "$repo/scripts/linters.sh" "$@" \
    >/dev/null 2>"$EXP_DIR/stderr" || rc=$?
  printf '%s' "$rc"
}
args() { cat "$EXP_DIR/args.$1" 2>/dev/null || echo "(not run)"; }

check "all pass: status 0" "0" "$(lint --)"
check "actionlint: the workflow files" ".github/workflows/ci.yaml" "$(args actionlint)"
check "shellcheck: *.sh and bash files without extension, new files too, not *.tmpl or ignored" \
  "--external-sources bin/tool lib.sh new.sh scripts/linters.sh" "$(args shellcheck | tr ' ' '\n' | LC_ALL=C sort | one_line)"
check "yamllint: *.yml and *.yaml with .yamllint.yml, not *.tmpl" \
  "--config-file .yamllint.yml .github/workflows/ci.yaml docs/data.yml" "$(args yamllint)"
check "markdownlint: *.md with .markdownlint.yaml" \
  "--config .markdownlint.yaml README.md" "$(args markdownlint)"
check "one linter fails: status 1" "1" "$(lint STUB_FAIL_yamllint=1 --)"
check "one linter fails: the others still run" "yes" \
  "$([ -f "$EXP_DIR/args.markdownlint" ] && [ -f "$EXP_DIR/args.actionlint" ] && echo yes || echo no)"
check "one linter fails: named in the summary" "## failed: yamllint" "$(tail -1 "$EXP_DIR/stderr")"
check "one linter by name: only that one runs" "0 (not run)" \
  "$(lint -- shellcheck) $(args yamllint)"
check "unknown linter: status 2, nothing runs" "2 (not run)" "$(lint -- eslint) $(args actionlint)"

finish
