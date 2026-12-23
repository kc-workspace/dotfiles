#!/usr/bin/env bash
#MISE description="Check that the MegaLinter action, its image and the pins in .mise/config.toml agree (network, docker)"

## Checks that the MegaLinter pins agree, so `mise run linters` runs what the CI job `lint` runs.
## Run by that job before MegaLinter (as .mise/tasks/linters/pins.sh: the runner has no mise);
## locally `mise run linters:pins`. Needs the network (GitHub) and docker, so it is not part of
## tests/ (tests/source/08-ci-linters.sh runs it with stubs).
##   1. the commit the action is pinned to in .github/workflows/main.yaml is the commit of the tag
##      in the comment after it (`uses: oxsecurity/megalinter/flavors/<flavor>@<sha>  # <tag>`)
##   2. the image the action runs at that commit (flavors/<flavor>/action.yml) is the image named
##      in .mise/config.toml
##   3. the versions of actionlint, shellcheck, yamllint and markdownlint-cli in that image equal
##      the versions .mise/config.toml pins
##
## Usage: .mise/tasks/linters/pins.sh (no arguments)
##
## Environment (for the tests):
##   MEGALINTER_REPO_URL  git repository of the action (default: GitHub)
##   MEGALINTER_RAW_URL   raw file URL prefix of that repository (default: GitHub)
##
## Exit status: 0 every pin agrees, 1 a pin differs, 2 usage, or something that cannot be read: a
## pin, the tag (git), the action (curl) or the image (docker). A network or docker error is
## status 2, never 0: the check fails closed.

set -euo pipefail

cd "$(dirname "$0")/../../.."

repo_url="${MEGALINTER_REPO_URL:-https://github.com/oxsecurity/megalinter.git}"
raw_url="${MEGALINTER_RAW_URL:-https://raw.githubusercontent.com/oxsecurity/megalinter}"
workflow=".github/workflows/main.yaml"
mise_config=".mise/config.toml"

[ "$#" -eq 0 ] || {
  sed -n '15p' "$0" | sed 's/^## //' >&2
  exit 2
}

failed=0
## check <name> <expected> <actual>
check() {
  if [ "$2" = "$3" ]; then
    printf 'PASS  %s: %s\n' "$1" "$3"
  else
    printf 'FAIL  %s: expected %s, got %s\n' "$1" "$2" "${3:-(nothing)}"
    failed=1
  fi
}
## unreadable <what> - stop with status 2: something could not be read
unreadable() {
  echo "cannot read $1" >&2
  exit 2
}
## need <name> <value> - stop with status 2 when a pin could not be read
need() {
  [ -n "$2" ] || unreadable "$1"
}

pin="$(sed -n 's|^ *uses: oxsecurity/megalinter/flavors/\([a-z_]*\)@\([0-9a-f]\{40\}\)  # \(v[0-9.]*\)$|\1 \2 \3|p' "$workflow")"
need "the MegaLinter action in $workflow" "$pin"
read -r flavor sha tag <<<"$pin"
image="$(grep -o 'ghcr\.io/oxsecurity/megalinter-[a-z_]*:v[0-9.]*' "$mise_config" | head -1)"
need "the MegaLinter image in $mise_config" "$image"

## 1. the tag's commit; an annotated tag is peeled (refs/tags/<tag>^{})
refs="$(git ls-remote "$repo_url" "refs/tags/$tag" "refs/tags/$tag^{}")" ||
  unreadable "the tags of $repo_url (git ls-remote failed)"
tag_sha="$(awk -v ref="refs/tags/$tag^{}" '$2 == ref { print $1 }' <<<"$refs")"
[ -n "$tag_sha" ] || tag_sha="$(awk -v ref="refs/tags/$tag" '$2 == ref { print $1 }' <<<"$refs")"
check "action commit is the commit of $tag" "$tag_sha" "$sha"

## 2. the image of the action at that commit
action_yml="$(curl -fsSL "$raw_url/$sha/flavors/$flavor/action.yml")" ||
  unreadable "flavors/$flavor/action.yml at $sha (curl failed)"
action_image="$(sed -n 's|^ *image: *"\{0,1\}docker://\([^"]*\)"\{0,1\} *$|\1|p' <<<"$action_yml")"
check "image of the action is the image in $mise_config" "$image" "$action_image"
need "the image of flavors/$flavor/action.yml at $sha" "$action_image"

## 3. the linter versions in that image
versions="$(docker run --rm --entrypoint sh "$action_image" -c \
  'actionlint -version; shellcheck --version; yamllint --version; markdownlint --version')" ||
  unreadable "the linter versions in $action_image (docker run failed)"
## pinned <tool key> - the version .mise/config.toml pins for a [tools] key (quoted or not)
pinned() {
  sed -n "s|^\"\{0,1\}$1\"\{0,1\} *= *\"\([^\"]*\)\"$|\1|p" "$mise_config"
}
check "actionlint" "$(pinned actionlint)" "$(sed -n '1p' <<<"$versions")"
check "shellcheck" "$(pinned shellcheck)" "$(sed -n 's/^version: //p' <<<"$versions")"
check "yamllint" "$(pinned pypi:yamllint)" "$(sed -n 's/^yamllint //p' <<<"$versions")"
check "markdownlint-cli" "$(pinned npm:markdownlint-cli)" "$(tail -1 <<<"$versions")"

exit "$failed"
