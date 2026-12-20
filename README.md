# kc's dotfiles

Personal dotfiles for [kamontat](https://github.com/kamontat), managed with
[chezmoi](https://www.chezmoi.io). This is v2: the data model from
[`docs/REDESIGN.md`](docs/REDESIGN.md), built up from an empty source.
**No files are managed yet**: only the config template and data exist, so `chezmoi init` writes
chezmoi's own config (`~/.config/chezmoi/chezmoi.yaml`) and `chezmoi apply` writes nothing.

v1 (the previous dotfiles) is at git tag [`v2026.12.1`](https://github.com/kc-workspace/dotfiles/tree/v2026.12.1).

```
.chezmoiroot                        # home
.chezmoiversion                     # pinned chezmoi version
mise.toml                           # tools, sandbox:start / sandbox:stop
docs/
  REDESIGN.md                       # the design
  data-v2.yaml                      # v2 data in one file (split into home/.chezmoidata)
  data-v1.yaml                      # v1 data dump, for comparison
sandbox/                            # docker sandbox, the only place this source applies
tests/
  chezmoi/                          # chezmoi behavior the design relies on
  source/                           # checks on the real source (host guard)
home/
  .chezmoi.yaml.tmpl                # host guard, profile.name / profile.variant / platform
  .chezmoiignore                    # host guard
  .chezmoidata/
    _definitions/profiles.yaml      # names, variants, default variant
    _definitions/featureFlags/*.yaml  # one file per namespace (secret, command, package, ...)
    _base.yaml                      # _base
    dynamic/<platform>.yaml         # _dynamic.<platform>.<name> and <name>/<variant>
```

The data files are split from [`docs/data-v2.yaml`](docs/data-v2.yaml); edit them in `home/.chezmoidata`.

## Try it

> **This source is sandbox-only for now.** It does nothing on a real machine (see [Host guard](#host-guard)).

```shell
mise run sandbox:start alpine --apply   # init + apply, then a shell in the container
mise run sandbox:stop                   # throw it away
```

Three ways to start (init + apply, init only, raw) are in [`sandbox/README.md`](sandbox/README.md).

## Host guard

The sandbox image has a root-owned marker file, `/etc/kdf-sandbox` (`sandbox/Dockerfile`). Without it:

1. `home/.chezmoi.yaml.tmpl` fails first, so `chezmoi init` cannot write a config.
2. `home/.chezmoiignore` ignores every target (`**`), so on a machine that already has a
   `chezmoi.yaml` the commands `apply`, `update`, `diff`, `status` and `managed` see nothing:
   no files, directories, removals, scripts or externals.

Without the marker `.chezmoiignore` must render `**` and nothing else (a `!pattern` line would beat
it); other patterns go in its marker-present branch.

Not covered:

- `chezmoi update` still pulls the source repository.
- Templates of `.chezmoiexternal.*` / `.chezmoiremove` are still executed (their entries are
  ignored), so such a template must check the marker itself before calling anything with side effects.
- With an existing config, `status` / `diff` print "config file template has changed, run chezmoi
  init"; that `init` fails on the guard and leaves the existing config untouched.

## What the config template does

1. Fails without the sandbox marker (see [Host guard](#host-guard)).
2. Reads `.chezmoidata` itself (it is not in `.` during `init`, see [`tests/chezmoi`](tests/chezmoi/README.md) 04).
3. `platform` first, then `profile`, then `variant` (see below).
4. `profile.name`: detected (`GITHUB_ACTIONS=true` gives actions, `DOCKER=true` gives docker,
   otherwise machine).
5. `profile.variant`: default from `_definitions.profiles.<name>.defaultVariant`.
6. `platform`: detected (`darwin`, `linux/<os-release id>`).
7. Fails if `_dynamic.<platform>.<name>/<variant>` does not exist.
8. Saves the answers in `chezmoi.yaml` under `data._overrides.settings`.

These are the only prompts, asked in that order (`platform`, `profile`, `variant`) and saved once.
Without a TTY, `--promptDefaults` takes the detected / default values and
`--promptString "variant=minimal"` (or `"platform=...,profile=...,variant=..."`) sets them. Change a
saved answer with `--prompt` plus `--promptString` (see [`tests/chezmoi`](tests/chezmoi/README.md) 06, 07). Invalid values fail
with the allowed list.

## Tests

Both run chezmoi against an isolated temp source, destination, config and state, so they are safe
on any machine.

```shell
bash tests/chezmoi/run-all.sh          # chezmoi behavior the design relies on
bash tests/source/01-host-guard.sh     # host guard on the real home/ (in the sandbox: the opposite)
```

## Next

- Flag helper in `.chezmoitemplates/` (merge `_definitions` default, `_base`, `<name>`,
  `<name>/<variant>`, `_overrides`, with the list rules from `docs/REDESIGN.md`), and `requires` checks.
- Then add managed files one namespace at a time.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).
