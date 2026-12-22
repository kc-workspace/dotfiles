#!/usr/bin/env bash

## Long-running Linux sandbox for this chezmoi source. See README.md.
##
## Usage:
##   sandbox.sh start [ubuntu|debian|alpine] [docker|machine|actions] [--init|--apply] [chezmoi init args...]
##   sandbox.sh stop  [ubuntu|debian|alpine] [docker|machine|actions]   # no args: stop every sandbox
##
## start creates the container (or reuses a running one), optionally runs `chezmoi init` (--init) or
## `chezmoi init --apply` (--apply), then opens zsh inside it. Exiting the shell keeps it running.
##
## Environment:
##   SANDBOX_KEY=1   mount ~/.config/chezmoi/key.txt read-only (on create)
##   GITHUB_TOKEN    passed through when set (on create), avoids GitHub API rate limits

set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
source="$(cd "$here/.." && pwd)"
label="kdf.sandbox=true"
# shellcheck disable=SC2016 # expanded inside the container
sync='rsync -a --delete --exclude=.git --exclude=.claude /opt/kdf/ "$HOME/.local/share/chezmoi/"'
home="/home/kamontat"

usage() {
  sed -n '4,6p' "$0" | sed 's/^## //' >&2
  exit 2
}

## parse [distro] [profile] into $distro $profile $name; leaves the rest (options only) in $rest
parse_target() {
  distro="ubuntu" profile="docker"
  case "${1:-}" in ubuntu | debian | alpine) distro="$1" && shift ;; esac
  case "${1:-}" in docker | machine | actions) profile="$1" && shift ;; esac
  name="kdf-sandbox-$distro-$profile"
  rest=("$@")
  case "${1:-}" in "" | -*) ;; *) echo "unknown argument: $1" >&2 && usage ;; esac
}

is_running() {
  [ "$(docker container inspect --format '{{.State.Running}}' "$1" 2>/dev/null)" = "true" ]
}

create() {
  local profile_env=()
  case "$profile" in
  docker) profile_env=(--env DOCKER=true) ;;
  actions) profile_env=(--env GITHUB_ACTIONS=true) ;;
  esac

  echo "## building kdf-sandbox:$distro" >&2
  docker buildx build --load --quiet \
    --build-arg "IMAGE=$distro:latest" \
    --build-arg "CHEZMOI_VERSION=$(cat "$source/.chezmoiversion")" \
    --tag "kdf-sandbox:$distro" \
    "$here" >/dev/null

  ## The repo is mounted read-only at /opt/kdf and copied (rsync, every second) into
  ## ~/.local/share/chezmoi, a normal writable git repo at chezmoi's default path. So chezmoi works
  ## without --source / --working-tree, and nothing is ever written to the host repo.
  local args=(--detach --name "$name" --hostname "$name" --label "$label"
    ${profile_env[@]+"${profile_env[@]}"} --volume "$source:/opt/kdf:ro")
  [ -n "${GITHUB_TOKEN:-}" ] && args+=(--env GITHUB_TOKEN)
  if [ "${SANDBOX_KEY:-0}" = "1" ]; then
    local key="$HOME/.config/chezmoi/key.txt"
    [ -f "$key" ] || {
      echo "SANDBOX_KEY=1 but $key does not exist" >&2
      exit 1
    }
    args+=(--volume "$key:$home/.config/chezmoi/key.txt:ro")
  fi

  echo "## creating $name (profile: $profile, source: $source read-only, synced every 1s)" >&2
  docker rm --force "$name" >/dev/null 2>&1 || true
  docker run "${args[@]}" "kdf-sandbox:$distro" sh -c "while :; do $sync; sleep 1; done" >/dev/null
  docker exec "$name" sh -c "$sync" ## first sync before chezmoi runs
}

start() {
  parse_target "$@"
  local mode=""
  case "${rest[0]:-}" in
  --init | --apply) mode="${rest[0]}" rest=("${rest[@]:1}") ;;
  "") ;;
  *) echo "unknown argument: ${rest[0]}" >&2 && usage ;; ## chezmoi args need --init / --apply first
  esac

  if is_running "$name"; then
    echo "## reusing running $name" >&2
  else
    create
  fi

  local tty=()
  [ -t 0 ] && tty=(--tty)
  if [ -n "$mode" ]; then
    local cmd=(chezmoi init --promptDefaults)
    [ "$mode" = "--apply" ] && cmd+=(--apply --force)
    echo "## $ ${cmd[*]} ${rest[*]+${rest[*]}}" >&2
    local rc=0
    docker exec --interactive ${tty[@]+"${tty[@]}"} "$name" "${cmd[@]}" ${rest[@]+"${rest[@]}"} || rc=$?
    [ "$rc" -eq 0 ] || echo "## chezmoi failed (exit $rc)" >&2
    [ -t 0 ] || exit "$rc"
  fi

  [ -t 0 ] || exit 0
  echo "## entering $name (exit keeps it running; stop: mise run sandbox:stop $distro $profile)" >&2
  exec docker exec --interactive --tty "$name" zsh
}

stop() {
  local names
  if [ "$#" -eq 0 ]; then
    names="$(docker ps --all --filter "label=$label" --format '{{.Names}}')"
  else
    parse_target "$@"
    [ "${#rest[@]}" -eq 0 ] || { echo "unknown argument: ${rest[0]}" >&2 && usage; }
    names="$name"
  fi
  [ -n "$names" ] || {
    echo "## no sandbox running" >&2
    return 0
  }
  for n in $names; do
    docker rm --force "$n" >/dev/null && echo "## stopped $n" >&2
  done
}

case "${1:-}" in
start) shift && start "$@" ;;
stop) shift && stop "$@" ;;
*) usage ;;
esac
