#!/usr/bin/env bash
#MISE description="Start (or reuse) a Linux sandbox and open zsh; --init / --apply runs chezmoi first"
#USAGE arg "[args]..." help="[ubuntu|debian|alpine] [docker|machine|actions] [--init|--apply] [chezmoi init args...]" var=#true double_dash="automatic"

## mise run sandbox:start [ubuntu|debian|alpine] [docker|machine|actions] [--init|--apply] [chezmoi init args...]
##
## Creates the container (or reuses a running one), optionally runs `chezmoi init` (--init) or
## `chezmoi init --apply` (--apply), then opens zsh inside it. Exiting the shell keeps it running.
## See docs/SANDBOX.md.
##
## Environment:
##   SANDBOX_KEY=1   mount ~/.config/chezmoi/key.txt read-only (on create)
##   GITHUB_TOKEN    passed through when set (on create), avoids GitHub API rate limits

set -euo pipefail

# shellcheck source=SCRIPTDIR/../../lib/sandbox.sh
source "$(dirname "$0")/../../lib/sandbox.sh"

# shellcheck disable=SC2016 # expanded inside the container
sync='rsync -a --delete --exclude=.git --exclude=.claude /opt/kdf/ "$HOME/.local/share/chezmoi/"'
home="/home/kamontat"

is_running() {
  [ "$(docker container inspect --format '{{.State.Running}}' "$1" 2>/dev/null)" = "true" ]
}

create() {
  local profile_env=()
  case "$profile" in
  docker) profile_env=(--env DOCKER=true) ;;
  actions) profile_env=(--env GITHUB_ACTIONS=true) ;;
  esac

  ## build context: the repository root (base reads .chezmoiversion); the ignore file next to the
  ## Dockerfile keeps .git and .claude out
  echo "## building kdf-sandbox:$distro (${dockerfile#"$sandbox_source"/}, target sandbox)" >&2
  docker buildx build --load --quiet \
    --file "$dockerfile" --target sandbox \
    --build-arg "IMAGE=$distro:latest" \
    --tag "kdf-sandbox:$distro" \
    "$sandbox_source" >/dev/null

  ## The repo is mounted read-only at /opt/kdf and copied (rsync, every second) into
  ## ~/.local/share/chezmoi, a normal writable git repo at chezmoi's default path. So chezmoi works
  ## without --source / --working-tree, and nothing is ever written to the host repo.
  local args=(--detach --name "$name" --hostname "$name" --label "$sandbox_label"
    ${profile_env[@]+"${profile_env[@]}"} --volume "$sandbox_source:/opt/kdf:ro")
  [ -n "${GITHUB_TOKEN:-}" ] && args+=(--env GITHUB_TOKEN)
  if [ "${SANDBOX_KEY:-0}" = "1" ]; then
    local key="$HOME/.config/chezmoi/key.txt"
    [ -f "$key" ] || {
      echo "SANDBOX_KEY=1 but $key does not exist" >&2
      exit 1
    }
    args+=(--volume "$key:$home/.config/chezmoi/key.txt:ro")
  fi

  echo "## creating $name (profile: $profile, source: $sandbox_source read-only, synced every 1s)" >&2
  docker rm --force "$name" >/dev/null 2>&1 || true
  docker run "${args[@]}" "kdf-sandbox:$distro" sh -c "while :; do $sync; sleep 1; done" >/dev/null
  docker exec "$name" sh -c "$sync" ## first sync before chezmoi runs
}

sandbox_parse_target "$@"
mode=""
case "${rest[0]:-}" in
--init | --apply) mode="${rest[0]}" rest=("${rest[@]:1}") ;;
"") ;;
*) echo "unknown argument: ${rest[0]}" >&2 && sandbox_usage ;; ## chezmoi args need --init / --apply first
esac

if is_running "$name"; then
  echo "## reusing running $name" >&2
else
  create
fi

tty=()
[ -t 0 ] && tty=(--tty)
if [ -n "$mode" ]; then
  cmd=(chezmoi init --promptDefaults)
  [ "$mode" = "--apply" ] && cmd+=(--apply --force)
  echo "## \$ ${cmd[*]} ${rest[*]+${rest[*]}}" >&2
  rc=0
  docker exec --interactive ${tty[@]+"${tty[@]}"} "$name" "${cmd[@]}" ${rest[@]+"${rest[@]}"} || rc=$?
  [ "$rc" -eq 0 ] || echo "## chezmoi failed (exit $rc)" >&2
  [ -t 0 ] || exit "$rc"
fi

[ -t 0 ] || exit 0
echo "## entering $name (exit keeps it running; stop: mise run sandbox:stop $distro $profile)" >&2
exec docker exec --interactive --tty "$name" zsh
