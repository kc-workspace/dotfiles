# Sandbox

A long-running Linux container for trying the v2 source (`v2/`) on a real system without touching
this machine. Inside, chezmoi is set up the way a real install is (`chezmoi init kc-workspace`):
`~/.local/share/chezmoi` is a normal git repo at the default path, so every command works without
`--source` / `--working-tree`.

How your edits get in: `v2/` is mounted **read-only** at `/opt/v2`, and the container copies it into
`~/.local/share/chezmoi` every second (`rsync --delete`, `.git` excluded). Edit on the host; the
container sees it within a second. Nothing is ever written to the host repo.

The image (`sandbox/Dockerfile`) has the OS, user `kamontat` with passwordless sudo, and chezmoi at
the version in `v2/.chezmoiversion`. Nothing is applied at build time. It is separate from
`docker/Dockerfile*` (the published image) and never pushed.

> This is the **only** supported way to run the v2 prototype. Never run it on this machine, not even
> with a temp `--source` / `--config`.

Run from `v2/` (or `mise -C v2 run ...` from the repo root).

```
mise run sandbox:start [ubuntu|debian|alpine] [docker|machine|actions] [--init|--apply] [chezmoi init args...]
mise run sandbox:stop  [ubuntu|debian|alpine] [docker|machine|actions]   # no target: stop every v2 sandbox
```

Defaults: `ubuntu docker`, and no chezmoi run. `--init` / `--apply` always pass `--promptDefaults`;
add `--promptString` to choose platform / profile / variant (e.g. `"variant=minimal"`).

- `start` reuses the container when it is already running; exiting the shell keeps it running.
- The profile is selected the way it is detected for real: `DOCKER=true`, `GITHUB_ACTIONS=true`, or
  neither (`machine`).
- Without a TTY (e.g. `</dev/null`) `start` runs chezmoi, exits with its status and skips the shell:
  useful as a smoke test.

| Variable | Effect (when the container is created) |
|---|---|
| `SANDBOX_KEY=1` | mount `~/.config/chezmoi/key.txt` read-only, to test encrypted files |
| `GITHUB_TOKEN` | passed through when set, avoids GitHub API rate limits |

## 1. Init and apply on start

```shell
mise run sandbox:start alpine --apply
## or choose the profile / variant
mise run sandbox:start ubuntu machine --apply --promptString "variant=minimal"
```

Runs `chezmoi init --apply`, then opens zsh in the container. Edit on the host, then in the container:

```shell
chezmoi diff && chezmoi apply
```

## 2. Init only on start, check, then apply by hand

```shell
mise run sandbox:start alpine --init
```

Runs `chezmoi init` (writes `~/.config/chezmoi/chezmoi.yaml`, changes nothing else), then opens zsh.
Check what would happen before applying:

```shell
cat ~/.config/chezmoi/chezmoi.yaml   # saved platform / profile / variant
chezmoi data                         # merged data the templates will see
chezmoi managed                      # files chezmoi would manage
chezmoi status                       # what apply would change (scripts excluded, see config)
chezmoi diff                         # full diff
chezmoi apply --dry-run --verbose    # everything apply would do, scripts included, without doing it
chezmoi apply                        # apply for real
```

To change an answer, run `--init` again with `--prompt` (the container is reused):

```shell
mise run sandbox:start alpine --init --prompt --promptString "variant=lite"
```

## 3. Raw start, then init and apply by hand

```shell
mise run sandbox:start alpine
```

Opens zsh with nothing configured: no `chezmoi.yaml`, nothing applied. Then in the container:

```shell
chezmoi init                                               # asks platform, profile, variant
chezmoi init --promptDefaults --promptString "variant=minimal"  # or answer without prompts
chezmoi diff                                               # check
chezmoi apply                                              # apply
## or both at once, like a real install
chezmoi init --apply
```

## Notes

- Edit on the host. Changes made to `~/.local/share/chezmoi` inside the container (`chezmoi add`,
  `chezmoi edit`) are overwritten by the next sync.
- `chezmoi update` has no remote to pull from; the sync replaces it.
- Containers created before this layout (repo mounted at `/opt/kdf`) do not work without `--source`;
  recreate them: `mise run sandbox:stop && mise run sandbox:start ...`.
- Start over with a clean container: `mise run sandbox:stop alpine && mise run sandbox:start alpine`.

## Limits

- Linux only. macOS (`machine` on `darwin`) cannot run in a container; it needs a macOS VM
  (e.g. [tart](https://tart.run) on Apple Silicon).
- Containers have no systemd, GUI or 1Password app, so related flags cannot be checked here.
- Package lists in the Dockerfile mirror `docker/Dockerfile*`; update both when prerequisites change.
