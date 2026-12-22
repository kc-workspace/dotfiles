#!/usr/bin/env bash

## Runs the linters of the CI job `lint` (MegaLinter, .mega-linter.yml) locally, on the same files
## and with the same config files. Run it through mise (`mise run linters`, or
## `mise run linters:<name>`): mise puts the versions pinned in mise.toml on PATH, the versions of
## the MegaLinter image.
##
## Usage: scripts/linters.sh [all|actionlint|shellcheck|yamllint|markdownlint]...  (default: all)
##
## Files: what git tracks plus new files it does not ignore, picked the way MegaLinter picks them:
##   actionlint    .github/workflows/*.yml, *.yaml
##   shellcheck    *.sh, *.bash, *.dash, *.ksh, and files without extension that start with
##                 `#!/usr/bin/env bash`
##   yamllint      *.yml, *.yaml
##   markdownlint  *.md (less .markdownlintignore, which markdownlint-cli reads itself)
## Go templates (*.tmpl) match none of these.
##
## Exit status: 0 every linter passed, 1 a linter failed, 2 usage.

set -euo pipefail

cd "$(dirname "$0")/.."

## tracked and new (not ignored) files that still exist, matching the given git pathspecs
files() {
  local f
  git ls-files -z --cached --others --exclude-standard -- "$@" |
    while IFS= read -r -d '' f; do
      [ -f "$f" ] && printf '%s\0' "$f"
    done
}

## files without extension (in their name) that start with the bash shebang MegaLinter looks for
bash_without_extension() {
  local f
  files | while IFS= read -r -d '' f; do
    case "${f##*/}" in *.*) continue ;; esac
    [ "$(head -c 19 "$f")" = '#!/usr/bin/env bash' ] && printf '%s\0' "$f"
  done
}

## run <name> <command...> -- <file source command...>: the command on the files, if there are any
run() {
  local name="$1" cmd=() list=() f
  shift
  while [ "$1" != "--" ]; do cmd+=("$1") && shift; done
  shift
  while IFS= read -r -d '' f; do list+=("$f"); done < <("$@")
  if [ "${#list[@]}" -eq 0 ]; then
    echo "## $name: no files" >&2
    return 0
  fi
  echo "## $name: ${#list[@]} files" >&2
  "${cmd[@]}" "${list[@]}"
}

actionlint_files() { files '.github/workflows/*.yml' '.github/workflows/*.yaml'; }
shellcheck_files() {
  files '*.sh' '*.bash' '*.dash' '*.ksh'
  bash_without_extension
}
yamllint_files() { files '*.yml' '*.yaml'; }
markdownlint_files() { files '*.md'; }

lint() {
  case "$1" in
  actionlint) run actionlint actionlint -- actionlint_files ;;
  shellcheck) run shellcheck shellcheck --external-sources -- shellcheck_files ;;
  yamllint) run yamllint yamllint --config-file .yamllint.yml -- yamllint_files ;;
  markdownlint) run markdownlint markdownlint --config .markdownlint.yaml -- markdownlint_files ;;
  esac
}

usage() {
  sed -n '8p' "$0" | sed 's/^## //' >&2
  exit 2
}

linters=("$@")
if [ "${#linters[@]}" -eq 0 ] || [ "${linters[0]}" = "all" ]; then
  linters=(actionlint shellcheck yamllint markdownlint)
fi

failed=()
for linter in "${linters[@]}"; do
  case "$linter" in actionlint | shellcheck | yamllint | markdownlint) ;; *) usage ;; esac
done
for linter in "${linters[@]}"; do
  lint "$linter" || failed+=("$linter")
done

if [ "${#failed[@]}" -gt 0 ]; then
  echo "## failed: ${failed[*]}" >&2
  exit 1
fi
echo "## passed: ${linters[*]}" >&2
