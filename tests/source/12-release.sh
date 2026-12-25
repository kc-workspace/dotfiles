#!/usr/bin/env bash

## Release: what .github/workflows/release.yaml must keep (triggers, push and release behind the
## one publish switch, off while the host guard exists; both registries; the distro suffix on
## every tag; the bake targets), .github/actions/resolve-version (the next calendar version from
## the git tags, on temp repositories) and the dependabot docker directory.
## Offline: nothing is built or pushed.

# shellcheck disable=SC2016 # workflow text in single quotes is meant literally
# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "12 release"

workflow="$REPO/.github/workflows/release.yaml"
resolve="$REPO/.github/actions/resolve-version/resolve-version.sh"
one_line() { tr '\n' ' ' | sed 's/ *$//'; }
## job <name> - the lines of one job of the workflow (from `  <name>:` to the next job)
job() {
  awk -v job="  $1:" '
    $0 == job { on = 1; next }
    on && /^  [a-z][a-z0-9_-]*:$/ { exit }
    on { print }
  ' "$workflow"
}
## block <key> - the lines indented below a top-level key of the workflow
block() {
  awk -v key="$1:" '
    $0 == key { on = 1; next }
    on && /^[^ #]/ { exit }
    on { print }
  ' "$workflow"
}

log ""
log "-- triggers and jobs"
check "pull_request into main, workflow_dispatch, weekly schedule" \
  'pull_request: branches: - main workflow_dispatch: schedule: - cron: "0 1 * * 1"' \
  "$(block on | grep -v '^ *##' | sed 's/^ *//' | one_line)"
check "no push trigger (a release is a schedule or a dispatch)" "" \
  "$(block on | grep -E '^  push:')"
check "job names" "prepare image release" \
  "$(block jobs | sed -n 's/^  \([a-z][a-z0-9_-]*\):$/\1/p' | one_line)"

log ""
log "-- the publish switch (off while the host guard exists)"
check "prepare: the switch is off" "enabled=false" \
  "$(job prepare | grep -E '^ *enabled=' | sed 's/^ *//')"
check "prepare: publish=true only when enabled, not a pull request, on main" "1 1 1" \
  "$(job prepare | grep -c '"$enabled" = true') $(job prepare | grep -c '"$EVENT" != pull_request') $(
    job prepare | grep -c '"$REF" = refs/heads/main')"
check "image: push only from the switch" "push: \${{ needs.prepare.outputs.publish == 'true' }}" \
  "$(job image | grep -E '^ *push:' | sed 's/^ *//')"
check "release: only from the switch" "if: \${{ needs.prepare.outputs.publish == 'true' }}" \
  "$(job release | grep -E '^    if:' | sed 's/^ *//')"
check "release: after prepare and image" "needs: [prepare, image]" \
  "$(job release | grep -E '^    needs:' | sed 's/^ *//')"

log ""
log "-- the images"
check "image: the bake workflow of docker/github-builder, pinned to a commit" "yes" \
  "$(job image | grep -qE '^    uses: docker/github-builder/\.github/workflows/bake\.yml@[0-9a-f]{40}  # v' &&
    echo yes || echo no)"
check "image: one run per distro of docker-bake.hcl" "ubuntu debian alpine" \
  "$(job image | sed -n '/distro:/,/uses:/p' | sed -n 's/^ *- //p' | one_line)"
check "image: target and file" "files: docker/docker-bake.hcl target: \${{ matrix.distro }}" \
  "$(job image | grep -E '^      (files|target):' | sed 's/^ *//' | one_line)"
check "image: both registries" "ghcr.io/kc-workspace/dotfiles kamontat/dotfiles" \
  "$(job image | sed -n '/meta-images:/,/^      [a-z#]/p' | sed -n 's/^        \([a-z]\)/\1/p' | one_line)"
check "image: the distro as suffix of every tag, latest included" \
  "latest=auto suffix=-\${{ matrix.distro }},onlatest=true" \
  "$(job image | sed -n '/meta-flavor:/,/^      [a-z#]/p' | sed -n 's/^        \([a-z]\)/\1/p' | one_line)"
check "image: the default tags of docker/metadata-action plus the version" \
  "type=schedule type=ref,event=branch type=ref,event=tag type=ref,event=pr type=semver,pattern={{version}},value=\${{ needs.prepare.outputs.version }}" \
  "$(job image | sed -n '/meta-tags:/,/^    [a-z#]/p' | sed -n 's/^        \(type=\)/\1/p' | one_line)"
check "no continue-on-error" "" "$(grep -n 'continue-on-error' "$workflow")"

log ""
log "-- resolve-version: the next calendar version"
## resolve <YYYY-M> <tags...> - the GITHUB_OUTPUT of the script in a temp repository with <tags>
resolve() {
  local repo="$EXP_DIR/resolve" date="$1"
  shift
  rm -rf "$repo" && mkdir -p "$repo"
  (
    cd "$repo" || exit 1
    ## a throwaway repository: no global or system git config (no signing set up, nothing of the
    ## owner's identity)
    export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
    git init --quiet
    git -c user.name=test -c user.email=test@example.invalid commit --quiet --allow-empty -m init
    for tag in "$@"; do git tag "$tag"; done
    GITHUB_OUTPUT="$repo/out" KDF_RESOLVE_DATE="$date" bash "$resolve" >/dev/null
    one_line <"$repo/out"
  )
}
check "no tag in the month: .0" "version=2026.12.0 tag=v2026.12.0" \
  "$(resolve 2026-12 v1.0.0 v2026.11.4)"
check "after .0 and .1: .2" "version=2026.12.2 tag=v2026.12.2" \
  "$(resolve 2026-12 v2026.12.0 v2026.12.1)"
check "numeric order, not text (.10 after .9)" "version=2026.12.11 tag=v2026.12.11" \
  "$(resolve 2026-12 v2026.12.9 v2026.12.10 v2026.12.2)"
check "month without leading zero" "version=2027.1.0 tag=v2027.1.0" \
  "$(resolve 2027-1 v2026.12.3)"
check "other tags of the month are ignored (v2026.12.1-rc)" "version=2026.12.1 tag=v2026.12.1" \
  "$(resolve 2026-12 v2026.12.0 v2026.12.1-rc)"
check "the action runs the script" 'run: ${{ github.action_path }}/resolve-version.sh' \
  "$(grep -E '^ *run:' "$REPO/.github/actions/resolve-version/action.yaml" | sed 's/^ *//')"
check "the script is executable" "yes" "$([ -x "$resolve" ] && echo yes || echo no)"

log ""
log "-- dependabot"
check "docker updates read docker/" "directory: /docker" \
  "$(sed -n '/package-ecosystem: docker/,/schedule:/p' "$REPO/.github/dependabot.yml" | grep 'directory:' |
    sed 's/^ *//')"

finish
