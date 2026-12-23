#!/usr/bin/env bash
#MISE description="Stop and remove the sandbox (all sandboxes when no target is given)"
#USAGE arg "[args]..." help="[ubuntu|debian|alpine] [docker|machine|actions]" var=#true double_dash="automatic"

## mise run sandbox:stop [ubuntu|debian|alpine] [docker|machine|actions]
##
## Removes the container of that target; with no target, every sandbox (label kdf.sandbox=true).
## See docs/SANDBOX.md.

set -euo pipefail

# shellcheck source=SCRIPTDIR/../../lib/sandbox.sh
source "$(dirname "$0")/../../lib/sandbox.sh"

if [ "$#" -eq 0 ]; then
  names="$(docker ps --all --filter "label=$sandbox_label" --format '{{.Names}}')"
else
  sandbox_parse_target "$@"
  [ "${#rest[@]}" -eq 0 ] || { echo "unknown argument: ${rest[0]}" >&2 && sandbox_usage; }
  names="$name"
fi
[ -n "$names" ] || {
  echo "## no sandbox running" >&2
  exit 0
}
for n in $names; do
  docker rm --force "$n" >/dev/null && echo "## stopped $n" >&2
done
