#!/usr/bin/env bash

## Docker: the sandbox images in docker/ (one Dockerfile per OS family, the same after the OS
## block, the marker only in the target sandbox) and how the sandbox tasks pick the Dockerfile.
## Offline: nothing is built (mise run sandbox:start builds them).

# shellcheck disable=SC2016 # Dockerfile and task text in single quotes is meant literally
# shellcheck source=SCRIPTDIR/lib.sh
source "$(dirname "$0")/lib.sh"
title "10 docker"

docker_dir="$REPO/docker"
families="alpine debian"
one_line() { tr '\n' ' ' | sed 's/ *$//'; }
## shared <family> - the lines from `## ---- shared ----` to the end of <family>.Dockerfile
shared() { sed -n '/^## ---- shared ----$/,$p' "$docker_dir/$1.Dockerfile"; }
## stages <family> - the FROM lines of <family>.Dockerfile
stages() { grep '^FROM ' "$docker_dir/$1.Dockerfile" | one_line; }

log ""
log "-- files"
check "exactly these files in docker/" \
  "alpine.Dockerfile alpine.Dockerfile.dockerignore debian.Dockerfile debian.Dockerfile.dockerignore" \
  "$(cd "$docker_dir" && git ls-files --cached --others --exclude-standard . | LC_ALL=C sort | one_line)"
check "no Dockerfile or .dockerignore at the repository root" "" \
  "$(cd "$REPO" && ls -d Dockerfile .dockerignore 2>/dev/null)"
for family in $families; do
  check "$family: ignore file keeps .git and .claude out" ".git .claude" \
    "$(grep -v -e '^##' -e '^$' "$docker_dir/$family.Dockerfile.dockerignore" | one_line)"
done

log ""
log "-- the two Dockerfiles"
check "debian: stages base (from IMAGE), sandbox" 'FROM ${IMAGE} AS base FROM base AS sandbox' \
  "$(stages debian)"
check "alpine: stages base (from IMAGE), sandbox" 'FROM ${IMAGE} AS base FROM base AS sandbox' \
  "$(stages alpine)"
check "debian: installs with apt, alpine with apk" "apt apk" \
  "$(grep -q 'apt-get install' "$docker_dir/debian.Dockerfile" && printf apt) $(
    grep -q 'apk add' "$docker_dir/alpine.Dockerfile" && printf apk)"
check "both have the shared section" "1 1" \
  "$(grep -c '^## ---- shared ----$' "$docker_dir/debian.Dockerfile") $(
    grep -c '^## ---- shared ----$' "$docker_dir/alpine.Dockerfile")"
shared debian >"$EXP_DIR/shared.debian"
shared alpine >"$EXP_DIR/shared.alpine"
check "the shared section is the same in both (keep the two in step)" "same" \
  "$(diff "$EXP_DIR/shared.debian" "$EXP_DIR/shared.alpine" && echo same)"
for family in $families; do
  file="$docker_dir/$family.Dockerfile"
  ## after <stage> - the lines of the stage <stage> (from its FROM to the next FROM)
  after() { awk -v stage="$1" '/^FROM / { on = ($NF == stage); next } on { print }' "$file"; }
  check "$family: the marker only in the target sandbox" "0 1" \
    "$(after base | grep -c 'kdf-sandbox') $(after sandbox | grep -c '^RUN sudo touch /etc/kdf-sandbox$')"
  check "$family: chezmoi at the version of .chezmoiversion" "yes" \
    "$(grep -q 'source=.chezmoiversion' "$file" && grep -q 'cat /tmp/.chezmoiversion' "$file" &&
      echo yes || echo no)"
  check "$family: no profile env in the image (sandbox:start sets it per container)" "" \
    "$(grep -nE '^ENV +(DOCKER|GITHUB_ACTIONS)=' "$file")"
  check "$family: user kamontat with uid 1000" "yes" \
    "$(grep -q '^ARG USER=kamontat$' "$file" && grep -qE -- '(--uid|-u) 1000' "$file" && echo yes || echo no)"
done

log ""
log "-- sandbox tasks pick the Dockerfile"
## target <args...> - "<container> <Dockerfile relative to the repository>" sandbox:start would use
target() {
  (
    # shellcheck source=SCRIPTDIR/../../.mise/lib/sandbox.sh
    source "$REPO/.mise/lib/sandbox.sh"
    sandbox_parse_target "$@"
    printf '%s %s' "$name" "${dockerfile#"$REPO"/}"
  )
}
check "default: ubuntu, docker profile, debian.Dockerfile" \
  "kdf-sandbox-ubuntu-docker docker/debian.Dockerfile" "$(target)"
check "debian machine: debian.Dockerfile" \
  "kdf-sandbox-debian-machine docker/debian.Dockerfile" "$(target debian machine)"
check "alpine actions: alpine.Dockerfile" \
  "kdf-sandbox-alpine-actions docker/alpine.Dockerfile" "$(target alpine actions --apply)"
check "start builds the target sandbox of that Dockerfile, the repository root as context" "3" \
  "$(grep -c -e '--file "$dockerfile" --target sandbox' -e '"IMAGE=$distro:latest"' \
    -e '^    "$sandbox_source" >/dev/null$' "$REPO/.mise/tasks/sandbox/start.sh")"

finish
