# chezmoi behavior tests

These tests pin down chezmoi behavior that this repo **relies on** (data merging, the config template
during `init`, prompts). If a chezmoi upgrade changes any of it, a check fails and points at exactly
what changed.

Each scenario runs chezmoi against an isolated temp dir (source, config, state); your real chezmoi
setup is never touched. Last verified with chezmoi **v2.74.0** (`.chezmoiversion`).

```shell
## from the repo root
bash tests/chezmoi/run-all.sh                 # all scenarios, exit 1 if any check fails
bash tests/chezmoi/08-prompt-gated-by-flag.sh # one scenario
```

Every step is printed: the files a scenario writes, each `$ cz ...` command, its output, the generated
`chezmoi.yaml`, and the PASS / FAIL check. A note is printed when the installed chezmoi differs from
`.chezmoiversion`.

## Relied-on behavior

| # | Behavior | Why we rely on it | Used by |
|---|---|---|---|
| 01 | Precedence: `.chezmoidata` < config `data:` < `--override-data-file` < `--override-data` | Layer order of `_base` / `_dynamic` / `_prompts` / `_overrides` | `docs/REDESIGN.md` (v2 layers) |
| 02 | Maps merge deep, lists **replace**, at every layer and across `.chezmoidata` files; dotted keys stay one key | Presets and overrides can replace a list; flags kept as a map so one flag can change alone; setting names are dotted | `docs/REDESIGN.md` (merge rules) |
| 03 | `--override-data-file` applies only to that run | Explains why presets must be saved at `init` to persist | `docs/REDESIGN.md` (presets) |
| 04 | In `.chezmoi.yaml.tmpl` during `init`: `.chezmoidata` and override data are **not** in `.`; `.chezmoi.args`, `.chezmoi.sourceDir` and `.chezmoitemplates` (`includeTemplate`) are available | Config template reads `.chezmoidata` itself via `glob .chezmoi.sourceDir`, and checks the chosen layer with a `cdata` helper | `home/.chezmoi.yaml.tmpl` |
| 05 | `init` can find `--override-data-file` in `.chezmoi.args`, read it, and save it into config | Persist a preset chosen at `init` | `docs/REDESIGN.md` (presets) |
| 06 | First `init` with `prompt*Once` and no TTY fails unless `--promptDefaults` / `--promptString` | Why the sandbox passes `--promptDefaults` | `.mise/tasks/sandbox/start.sh` (`--init` / `--apply`) |
| 07 | With a cached answer: `prompt*Once` does not ask; `--promptString` alone is ignored; `--prompt` asks again; `--prompt --promptString` replaces it | Cached profile / platform / flags survive re-`init` | `home/.chezmoi.yaml.tmpl` |
| 08 | Template can gate prompts on `has "--prompt" .chezmoi.args`; without it no TTY is needed | "Prompt only when `--prompt` is passed" design | `docs/REDESIGN.md` (prompts) |
| 09 | `promptChoiceOnce` with a list path saves nested keys; a later prompt's default can depend on an earlier answer; it is answered by `--promptChoice "<prompt text>=<value>"` (**not** `--promptString`); cached rules same as 07 | Profile name auto-detected, variant default per name, both overridable | `docs/REDESIGN.md` (profiles) |
| 10 | `dig` works with keys containing `/`; a template can `fail` when a layer is missing | `_dynamic.<platform>.<name>/<variant>` lookup | `docs/REDESIGN.md` (data layers) |
| 11 | After an apply `chezmoi verify` exits 0; it exits 1 when a managed target has other contents (plain or template), lost its executable bit or is missing; unmanaged and ignored files do not count | CI checks every managed target byte for byte after the real apply | `.github/workflows/main.yaml` (step Verify managed files) |
| 12 | A plain `run_` script makes `chezmoi verify` exit 1 right after a correct apply; `verify --exclude scripts` exits 0 then, and still exits 1 on a changed or missing file | CI verifies files only (`--exclude scripts`); kdf-verify.sh checks what scripts do | `.github/workflows/main.yaml` (step Verify managed files) |
| 13 | After a `run_onchange_` script ran, a change of its text makes `diff` show the whole new script as added (unchanged lines too), with no removal of the old text, not a diff against the last run; `status` only reports the script as to be run (`R`). The checks read the behavior, not the format: only a real diff says the workaround can go, other output asks for a manual check | Why every script writes its data to a managed state file under `~/.local/share/kdf/`; when this fails because chezmoi shows a real diff, that workaround can go | `AGENTS.md` (Scripts), `home/dot_local/share/kdf/`, `docs/REDESIGN.md` (visible script state) |
| 14 | A template that calls `abortEmpty` renders empty (text before it too): `apply` writes no file, removes an existing one (also one chezmoi never wrote) and does not run a script; `verify --exclude scripts` passes; `managed` still lists the targets | A disabled flag's targets are removed instead of ignored, without `.chezmoiignore` entries | `home/dot_zshrc.tmpl`, `home/dot_gitconfig.tmpl`, `home/dot_local/share/kdf/dependencies-*`, `home/.chezmoiscripts/` |

## When a check fails

1. Run the failing scenario alone and read the printed commands and output:
   `bash tests/chezmoi/<scenario>.sh`
2. Reproduce by hand if needed (see below), and check the chezmoi release notes for the version
   change: <https://github.com/twpayne/chezmoi/releases>.
3. Update the code listed in **Used by** for that row, or pin `.chezmoiversion` back.
4. Update the scenario's expected value **and** this table, so the test describes the new behavior.

To add a scenario: copy an existing script, keep the `NN-name.sh` pattern (picked up by `run-all.sh`),
and add a row above.

## Run the commands yourself

```shell
KEEP=1 bash tests/chezmoi/05-init-persist-override-file.sh
## last lines print: ## kept: <dir>
source <dir>/env.sh                  # defines `cz` and $EXP_DIR
cz init --override-data-file "$EXP_DIR/override.yaml"
cz execute-template '{{ .preset }}'
cat "$EXP_DIR/chezmoi.yaml"
rm -rf "$EXP_DIR"                    # clean up when done
```

| Variable | Effect |
|---|---|
| `KEEP=1` | keep the temp dir and print how to reuse it |
| `INTERACTIVE=1` | do not redirect stdin or pass `--no-tty`, so `prompt*` functions ask you on a real TTY (scenarios expecting "no TTY" will then fail their check) |

## Files

| File | Purpose |
|---|---|
| `lib.sh` | Isolated `cz` runner, `run` / `render` / `write` / `check` helpers, version note |
| `NN-*.sh` | One scenario each; exits non-zero on any failed check |
| `run-all.sh` | Runs every scenario and prints a summary |
