#!/usr/bin/env bash

## Docker: the images in docker/ (one Dockerfile per OS family, the same after the OS block, the
## marker only in the target sandbox, the target release of the dotfiles image with its apply
## commented out while the host guard exists, docker-bake.hcl) and how the sandbox tasks pick the
## Dockerfile. Offline: nothing is built (mise run sandbox:start, docker buildx bake build them).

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
  "alpine.Dockerfile alpine.Dockerfile.dockerignore debian.Dockerfile debian.Dockerfile.dockerignore docker-bake.hcl" \
  "$(cd "$docker_dir" && git ls-files --cached --others --exclude-standard . | LC_ALL=C sort | one_line)"
check "no Dockerfile or .dockerignore at the repository root" "" \
  "$(cd "$REPO" && ls -d Dockerfile .dockerignore 2>/dev/null)"
for family in $families; do
  check "$family: ignore file keeps .git and .claude out" ".git .claude" \
    "$(grep -v -e '^##' -e '^$' "$docker_dir/$family.Dockerfile.dockerignore" | one_line)"
done

log ""
log "-- the two Dockerfiles"
check "debian: stages base (from IMAGE), sandbox, release" \
  'FROM ${IMAGE} AS base FROM base AS sandbox FROM base AS release' "$(stages debian)"
check "alpine: stages base (from IMAGE), sandbox, release" \
  'FROM ${IMAGE} AS base FROM base AS sandbox FROM base AS release' "$(stages alpine)"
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
  check "$family: the marker only in the target sandbox" "0 1 0" \
    "$(after base | grep -c 'kdf-sandbox') $(after sandbox | grep -c '^RUN sudo touch /etc/kdf-sandbox$') $(
      after release | grep -c 'kdf-sandbox')"
  check "$family: release copies the source, its apply commented out (host guard), starts zsh" \
    'COPY --chown=$USER . /home/$USER/.local/share/chezmoi # RUN DOCKER=true chezmoi init --apply --force --promptDefaults CMD ["zsh"]' \
    "$(after release | grep -v -e '^##' -e '^$' -e '^ARG ' | one_line)"
  check "$family: no uncommented chezmoi init or apply in any stage" "" \
    "$(grep -nE '^RUN .*chezmoi (init|apply)' "$file")"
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

log ""
log "-- docker-bake.hcl: the dotfiles image of each distro"
bake="$docker_dir/docker-bake.hcl"
check "the default group: ubuntu, debian, alpine" 'targets = ["ubuntu", "debian", "alpine"]' \
  "$(sed -n '/^group "default"/,/^}/p' "$bake" | grep 'targets' | sed 's/^ *//')"
check "the matrix: the same distros" 'matrix = { distro = ["ubuntu", "debian", "alpine"] }' \
  "$(grep 'matrix' "$bake" | sed 's/^ *//;s/  */ /g')"
check "target release, linux/amd64 and linux/arm64, IMAGE from the distro" "3" \
  "$(grep -c -e '^  target *= "release"$' -e '^  platforms *= \["linux/amd64", "linux/arm64"\]$' \
    -e '^    IMAGE = "${distro}:latest"$' "$bake")"
check "alpine.Dockerfile for alpine, debian.Dockerfile for the others" \
  'dockerfile = distro == "alpine" ? "docker/alpine.Dockerfile" : "docker/debian.Dockerfile"' \
  "$(grep 'dockerfile' "$bake" | sed 's/^ *//;s/  */ /g')"
check "metadata placeholder target inherited" "2" \
  "$(grep -c -e '^target "docker-metadata-action" {}$' -e 'inherits *= \["docker-metadata-action"\]' "$bake")"

finish
