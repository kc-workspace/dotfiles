# dotfiles v2 prototype

A separate chezmoi source with the same layout as this repo (`.chezmoiroot` = `home`), used to build
the v2 data model from [`docs/REDESIGN.md`](docs/REDESIGN.md) without touching the real
dotfiles. **No files are managed yet**: only the config template and data exist.

```
v2/
  .chezmoiroot                        # home
  .chezmoiversion                     # copy of the repo root file
  mise.toml                           # sandbox:start / sandbox:stop
  docs/
    REDESIGN.md                       # the design
    data-v2.yaml                      # v2 data in one file (split into home/.chezmoidata)
    data-v1.yaml                      # v1 data dump, for comparison
  sandbox/                            # docker sandbox to try v2 (Dockerfile, sandbox.sh, README)
  tests/chezmoi/                      # chezmoi behavior the design relies on
  home/
    .chezmoi.yaml.tmpl                # profile.name / profile.variant / platform
    .chezmoidata/
      _definitions/profiles.yaml      # names, variants, default variant
      _definitions/featureFlags/*.yaml  # one file per namespace (secret, command, package, ...)
      _base.yaml                      # _base
      dynamic/<platform>.yaml         # _dynamic.<platform>.<name> and <name>/<variant>
    .chezmoitemplates/                # helpers go here (none yet)
```

The data files are split from [`docs/data-v2.yaml`](docs/data-v2.yaml); edit them here from now on.

## What the config template does

1. Reads `.chezmoidata` itself (it is not in `.` during `init`, see [`tests/chezmoi`](tests/chezmoi/README.md) 04).
2. `platform` first, then `profile`, then `variant` (see below).
3. `profile.name`: detected (`GITHUB_ACTIONS=true` gives actions, `DOCKER=true` gives docker,
   otherwise machine).
4. `profile.variant`: default from `_definitions.profiles.<name>.defaultVariant`.
5. `platform`: detected (`darwin`, `linux/<os-release id>`).
6. Fails if `_dynamic.<platform>.<name>/<variant>` does not exist.
7. Saves the answers in `chezmoi.yaml` under `data._overrides.settings`.

These are the only prompts, asked in that order (`platform`, `profile`, `variant`) and saved once.
Without a TTY, `--promptDefaults` takes the detected / default values and
`--promptString "variant=minimal"` (or `"platform=...,profile=...,variant=..."`) sets them. Change a
saved answer with `--prompt` plus `--promptString` (see [`tests/chezmoi`](tests/chezmoi/README.md) 06, 07). Invalid values fail
with the allowed list.

## Try it

> **Never run the v2 prototype on this machine.**
> Always use the docker sandbox.

```shell
mise run sandbox:start alpine --apply   # init + apply, then a shell in the container
mise run sandbox:stop                   # throw it away
```

Three ways to start (init + apply, init only, raw) are in [`sandbox/README.md`](sandbox/README.md).

## Next

- Flag helper in `.chezmoitemplates/` (merge `_definitions` default, `_base`, `<name>`,
  `<name>/<variant>`, `_overrides`, with the list rules from `docs/REDESIGN.md`), and `requires` checks.
- Then move managed files over one namespace at a time.
