# shellcheck shell=bash

## Library of the linters tasks (.mise/tasks/linters/): runs the linters of the CI job `lint`
## (MegaLinter, .mega-linter.yml) locally, on the same files and with the same config files. Run
## it through mise (`mise run linters`, or `mise run linters:<name>`): mise puts the versions
## pinned in .mise/config.toml on PATH, the versions of the MegaLinter image.
##
## Usage (from a task): source this file, then `linters_main [all|<name>...]` (default: all)
##   names: actionlint shellcheck yamllint markdownlint
##
## Files: what git tracks plus new files it does not ignore, picked the way MegaLinter picks them:
##   actionlint    .github/workflows/*.yml, *.yaml
##   shellcheck    *.sh, *.bash, *.dash, *.ksh (MegaLinter v10.2.0 picks by extension first, so a
##                 file without extension is not linted, whatever its shebang; this is why the
##                 task files end in .sh)
##   yamllint      *.yml, *.yaml
##   markdownlint  *.md (less .markdownlintignore, which markdownlint-cli reads itself)
## Config files: .github/linters/ (MegaLinter's default LINTER_RULES_PATH).
## Go templates (*.tmpl) match none of these.
##
## Exit status of linters_main: 0 every linter passed, 1 a linter failed, 2 usage.

## tracked and new (not ignored) files that still exist, matching the given git pathspecs
linters_files() {
  local f
  git ls-files -z --cached --others --exclude-standard -- "$@" |
    while IFS= read -r -d '' f; do
      [ -f "$f" ] && printf '%s\0' "$f"
    done
}

## linters_run <name> <command...> -- <file source command...>: the command on the files, if any
linters_run() {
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

linters_actionlint_files() { linters_files '.github/workflows/*.yml' '.github/workflows/*.yaml'; }
linters_shellcheck_files() { linters_files '*.sh' '*.bash' '*.dash' '*.ksh'; }
linters_yamllint_files() { linters_files '*.yml' '*.yaml'; }
linters_markdownlint_files() { linters_files '*.md'; }

linters_lint() {
  case "$1" in
  actionlint) linters_run actionlint actionlint -- linters_actionlint_files ;;
  shellcheck) linters_run shellcheck shellcheck --external-sources -- linters_shellcheck_files ;;
  yamllint) linters_run yamllint yamllint --config-file .github/linters/.yamllint.yml -- linters_yamllint_files ;;
  markdownlint)
    linters_run markdownlint markdownlint --config .github/linters/.markdownlint.yaml -- linters_markdownlint_files
    ;;
  esac
}

## linters_main [all|<name>...] - run the linters from the repository root; exits with the status
linters_main() {
  local linters=("$@") failed=() linter
  if [ "${#linters[@]}" -eq 0 ] || [ "${linters[0]}" = "all" ]; then
    linters=(actionlint shellcheck yamllint markdownlint)
  fi
  for linter in "${linters[@]}"; do
    case "$linter" in
    actionlint | shellcheck | yamllint | markdownlint) ;;
    *)
      echo "unknown linter: $linter (actionlint shellcheck yamllint markdownlint)" >&2
      exit 2
      ;;
    esac
  done

  cd "$(dirname "${BASH_SOURCE[0]}")/../.." || exit 2
  for linter in "${linters[@]}"; do
    linters_lint "$linter" || failed+=("$linter")
  done

  if [ "${#failed[@]}" -gt 0 ]; then
    echo "## failed: ${failed[*]}" >&2
    exit 1
  fi
  echo "## passed: ${linters[*]}" >&2
}
