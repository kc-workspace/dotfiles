# shellcheck shell=bash disable=SC2034 # the variables are read by the tasks that source this file

## Library of the sandbox tasks (.mise/tasks/sandbox/): what start and stop share. See
## docs/SANDBOX.md.
##
## Usage (from a task): source this file, then `sandbox_parse_target "$@"`.

sandbox_source="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
sandbox_label="kdf.sandbox=true"
sandbox_usage_text="mise run sandbox:start [ubuntu|debian|alpine] [docker|machine|actions] [--init|--apply] [chezmoi init args...]
mise run sandbox:stop  [ubuntu|debian|alpine] [docker|machine|actions]   # no target: stop every sandbox"

sandbox_usage() {
  printf '%s\n' "$sandbox_usage_text" >&2
  exit 2
}

## sandbox_parse_target [distro] [profile] [options...] - sets $distro, $profile, $name (the
## container) and $dockerfile (docker/<family>.Dockerfile); leaves the rest (options only) in $rest
sandbox_parse_target() {
  distro="ubuntu" profile="docker"
  case "${1:-}" in ubuntu | debian | alpine) distro="$1" && shift ;; esac
  case "${1:-}" in docker | machine | actions) profile="$1" && shift ;; esac
  name="kdf-sandbox-$distro-$profile"
  case "$distro" in
  alpine) dockerfile="$sandbox_source/docker/alpine.Dockerfile" ;;
  *) dockerfile="$sandbox_source/docker/debian.Dockerfile" ;;
  esac
  rest=("$@")
  case "${1:-}" in "" | -*) ;; *) echo "unknown argument: $1" >&2 && sandbox_usage ;; esac
}
