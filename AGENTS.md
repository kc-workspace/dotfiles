# Agent guide

Personal dotfiles managed with [chezmoi](https://www.chezmoi.io). Read [README.md](README.md) for
the features and known issues, [CONTRIBUTING.md](CONTRIBUTING.md) for the layout, the data model
and the helpers, [docs/REDESIGN.md](docs/REDESIGN.md) for the design.

## Workflow

Follow [docs/WORKFLOW.md](docs/WORKFLOW.md) when working on this repository: an orchestrator
briefs a developer worker and an independent tester worker in Orca, and the owner approves before
anything merges. Find your role there (orchestrator, developer or tester) and keep to it.

## Safety

- This source is sandbox-only. Never run `chezmoi` against the real home, `~/.config/chezmoi` or
  `~/.local/share/chezmoi` of the machine you work on.
- Run chezmoi only through the isolated test runner (`tests/chezmoi/lib.sh`, `tests/source/lib.sh`:
  the `cz` function) or inside the docker sandbox (`mise run sandbox:start ...`).
- Keep the host guard intact: without `/etc/kdf-sandbox`, `home/.chezmoi.yaml.tmpl` must fail and
  `home/.chezmoiignore` must render `**` and nothing else. New ignore patterns and helper calls go
  in the marker-present branch.
- Only the `sandbox` target of `docker/*.Dockerfile` and the marker step of
  `.github/workflows/main.yaml` create the marker, both on a system that is thrown away. Never
  create it on a real machine, and never from a template, a script or a task of this source.
- Write probes as bash script files. Do not define short chezmoi-like function names in an
  interactive shell: they can collide with the owner's aliases.

## Commands

```shell
bash tests/chezmoi/run-all.sh           # chezmoi behavior the design relies on
bash tests/source/run-all.sh            # the real home/: host guard, helpers, flags, data
mise run sandbox:start alpine --apply   # init + apply in a container (also ubuntu, debian)
docker exec kdf-sandbox-alpine-docker bash .local/share/chezmoi/tests/source/run-all.sh
mise run sandbox:stop alpine            # by target: no target stops every sandbox
mise run linters                        # actionlint, shellcheck, yamllint, markdownlint (as CI)
```

Run both suites and `mise run linters` on the host after every change. Run the source suite in a
sandbox container when the change touches data, templates or anything `chezmoi apply` writes; the
host skips the apply path.

CI (`.github/workflows/main.yaml`, pull requests into `main` and pushes to it; the legacy v1
dotfiles live on the branch `v1`, with their own workflows) runs both suites, a real
`chezmoi init --apply` on the runner (no `--purge-binary`),
`chezmoi verify --exclude scripts` (every managed file equals the source; what a script does is
checked by kdf-verify.sh) and `~/.local/bin/kdf-verify.sh`
(installed by that apply). Keep its job names `lite` and `full`: they are the required status
checks. The job `lint` runs MegaLinter with only the four linters of `.mega-linter.yml`; their
configs are in `.github/linters/` (`.yamllint.yml`, `.markdownlint.yaml`; actionlint, shellcheck:
defaults; `.markdownlintignore` stays at the root, where markdownlint-cli reads it), and
`.mise/config.toml` pins the versions of the MegaLinter release the action uses: change both
together (the job's first step, `mise run linters:pins`, fails until they agree).
MegaLinter is configured only in `.mega-linter.yml`: no MegaLinter setting in the workflow (no
`env:` at workflow level or on the lint job or its steps, in any spelling of the key, no `with:` on
the action, and nothing in the lint job or `.mise/tasks/linters/pins.sh` writing
`$GITHUB_ENV`; `lite` and `full` may use it); `tests/source/08-ci-linters.sh` fails on any.
Fix what a linter reports. Turn a rule off for the whole repository in its config file, with the
reason above it. An inline directive (`# shellcheck disable=...`, `# yamllint disable-line ...`)
is allowed for one line or one file, with the reason in a comment next to it (on the same line,
or on the line above when the tool reads the whole comment).

The release workflow (`.github/workflows/release.yaml`, jobs `prepare`, `image`, `release`) builds
the dotfiles image (target `release` of `docker/*.Dockerfile`, through `docker/docker-bake.hcl`)
on every pull request. Its publish switch (`enabled=false` in `prepare`) stays off until the host
guard is removed: the `release` target never gets the marker, and its apply stays commented out;
`tests/source/10-docker.sh` and `12-release.sh` fail otherwise.

Every flag has one `cdata/featureFlags/helpers/getVerifyFile` line in the kdf-verify.sh template,
in flag name order (`tests/source/06-apply-verify.sh` fails on a missing one). When a flag starts to
manage a new target, add its checks to its verify file
(`home/.featureFlags/<namespace>/<name>/_verify.tmpl`, read by that helper while the flag is
enabled) and their cases to `tests/source/06-apply-verify.sh`.

## Feature flags

- Define a flag only when something reads it. No definitions or layer entries for flags that are
  not built yet.
- A flag is `{value, settings}`. `value` is a boolean, integer or string. A setting is one of those,
  a list of them, or a map of them (scalars only inside, keys without a dot). A setting name is 1
  to 3 parts joined by a dot; related settings share a setting group, the parts before the last
  (`history.size`, `title.mode`). The spec, every layer and `helpers/getSetting` use the same dotted
  name, never a nested map, and a setting name is never also a setting group.
- The definition declares the value and every setting in `spec`, the only place for defaults:
  `spec.value` is `{type: bool | int | str, default, choices?}`; a setting under `spec.settings`
  is `{type: bool | int | str | list | map, default, choices?, items?}` (`items`: the type of each
  item of a `list` or `map`, required there).
- Name a list setting in the plural (`paths`, `pathPrefixes`), a single value in the singular
  (`keymap`, `size`). A choice is a string setting with named values (`title.mode: none | path`),
  not a boolean, when more values may follow. List the named values in its `choices` (only in
  `_definitions`): a list, or a map when each value carries fixed data (needs `type: str`).
- A setting keeps its declared type in every layer.
- Disabled when `value` is `false`, `0` or `""`; enabled otherwise.
- Later layer wins: the `spec` defaults < `_base` < `_dynamic.<platform>.<name>` <
  `_dynamic.<platform>.<name>/<variant>` < `_overrides`. `settings` merges per setting name; each
  setting (a scalar, a list or a map) is replaced as a whole by a later layer. Inside one layer
  chezmoi has already merged maps deep (the data files of a layer; `_overrides` in `chezmoi.yaml`
  and `--override-data`), so a map setting set twice there is the union of both
  (`tests/chezmoi/02-merge-maps-and-lists.sh`).
- A flag name is `<namespace>/<name>` (lowercase letters, digits, `-`). It is also a directory
  name, so it must work on Windows: never `:` or other characters outside that set.
- The namespace is a topic for a generic flag (`shell/zsh`, `vcs/git`), and the group's name for a
  flag specific to a person or an organization (`<group-name>/<name>`: `kamontat/git`,
  `kamontat/ssh`, `smartertravel/aws`).
- A `tools/*`, `apps/*` or `packages/*` flag is an install flag: its value is the install method
  (`true` picks the first installer of the platform it supports, a string names one): its
  `spec.value` has `type: str` and `choices`, a map from each supported method to the package for
  it. It adds its own `if`
  block to `cdata/dependencies/helpers/list` and a verify file that checks the installed command.
  Install scripts stay `run_onchange_after_dependencies-<installer>.sh`, and each platform's
  installers stay in sort order (system installer first), so the scripts run in that order.
- Content of a flag (file parts, snippets) lives in `home/.featureFlags/<namespace>/<name>/` and
  is read with `cdata/featureFlags/helpers/getFile`. `home/.chezmoitemplates/` holds logic only.
  The flag directory is flat: `<file>.<ext>` only, grouped by a name prefix (`general-alias.tmpl`,
  `cleanup-compinit.tmpl`), never sub-directories. A name with a leading `_` is reserved for a file
  that a kdf command reads (`_verify.tmpl`, through `helpers/getVerifyFile`); `getFile` refuses it.
- Steps to add one are in [CONTRIBUTING.md](CONTRIBUTING.md#add-a-feature-flag).

## Data files (`home/.chezmoidata`)

- Block YAML for maps. Never a flow (JSON) map such as `{value: true}`; `{}` only for an empty map.
- A flow list (`[a, b]`) is fine when it is short: scalars only, one line, at most 100 columns.
  Longer lists, and lists where an item needs a comment, use block form.
- Every profile / variant key of a platform stays in `dynamic/<platform>.yaml`, even when empty:
  `chezmoi init` fails for a combination without a layer.

## Templates

- Managed templates and `.chezmoiignore` read flags and settings only through
  `home/.chezmoitemplates/cdata/*/helpers/`. Only `cdata/*/internal/` (and `validate`) read
  `_definitions`, `_base`, `_dynamic` and `_overrides`.
- No hard-coded platform, profile or variant checks: use the `cdata/settings/helpers/`.
- Helper names (`cdata/*/helpers/`): `get<Thing>` returns a value or an object (`getVal`,
  `getObj`, `getFile`), `is<State>` a boolean (`isEnabled`), `list` names, and a helper that acts
  keeps its verb (`render`, `renderApk`, `validate`). Exception: `cdata/directories/helpers/list`
  and `cdata/dependencies/helpers/list` return objects (`[{"flag", "path"}]`,
  `[{"flag", "name", "extrepo"}]`). `internal/` helpers are not bound by this.
- A managed template calls a helper once per file, with the name written out
  (`"name" "general-alias"`), never in a `range` over a list of names: easier to read
  (`tests/source/02-feature-flags.sh`).
- A helper starts with a TSDoc-style doc comment, then one blank line, then the code
  (`tests/source/13-helper-docs.sh`):
  - a summary of one or two sentences, one blank line, then the tags in this order: `@internal`
    (every `internal/` helper, and only those), `@remarks`, `@param`, `@returns` (exactly one),
    `@throws` (when it calls `fail`), `@see`, `@example` (at least one, each its own tag; a `->`
    line under it shows the result)
  - `@param {type} name - description`, one per dict key; `[name]` when optional; a helper that
    takes a plain input documents it as `.`. Types: `map`, `string`, `int`, `bool`, `list`,
    `any`, or several joined by `|`
  - `@returns {json}` (pipe to `fromJson`), `{text}` or `{none}`, then what it holds
  - lines at most 120 columns; a continued line is indented two more spaces, and a long
    `@example` call wraps the same way
  - a helper whose output starts with a newline may end its comment with `*/}}` (no right trim)
    and no blank line: the newline after the comment is the first line of the output
- Helpers that return JSON are piped to `fromJson`; integers come back as `int64`.

## Scripts (`home/.chezmoiscripts/`)

- `chezmoi diff` / `status` show a changed `run_onchange_` script as a whole new file, not a diff
  against what last ran. So every script writes the data it is rendered from to its own managed
  state file under `~/.local/share/kdf/` (`home/dot_local/share/kdf/`), one file per script, never
  one shared file: named after the script without `run_`, `once_`, `onchange_`, `before_`,
  `after_` and `.tmpl` (`run_onchange_after_directories.sh.tmpl` writes `directories.txt`). That
  file gives a real `+`/`-` diff.
- The state file and the script share one template in `home/.chezmoitemplates/cdata/<topic>/`, so
  they cannot disagree. The script keeps only a `sha256sum` of that data (so `run_onchange_` runs
  when it changes) plus the commands.
- `tests/chezmoi/13-run-onchange-diff-whole-script.sh` checks the chezmoi behavior behind this
  rule; when it fails because chezmoi shows a real diff for scripts, the rule can be dropped.

## Conventions

- Versions are calver. `.chezmoiversion` and `.mise/config.toml` pin chezmoi; keep them equal.
- mise: tools in `.mise/config.toml` (no root `mise.toml`), tasks as file tasks in `.mise/tasks/`
  (`<group>/<name>.sh` is the task `<group>:<name>`, `<group>/_default.sh` is `<group>`). A task
  file holds its own code and ends in `.sh` (shellcheck and MegaLinter pick files by extension);
  code that tasks share is a library in `.mise/lib/<group>.sh`, sourced. No `scripts/` directory.
- Docker: one Dockerfile per OS family in `docker/` (`debian.Dockerfile` for ubuntu and debian,
  `alpine.Dockerfile`), each with its ignore file next to it (`<name>.Dockerfile.dockerignore`)
  and the repository root as build context. Only the OS block differs; everything from
  `## ---- shared ----` on is the same in both (`tests/source/10-docker.sh`).
- Comments, by purpose:
  - `{{/* */}}`: internal, chezmoi-specific notes (rendering, helpers, the host guard, how the
    source works). Not installed.
  - `##`: documentation (what the file, section or setting is; usage). Installed with the file.
  - `#`: commented-out code only (uncommented it must be valid), and tool directives
    (`# shellcheck ...`).
- File header: after the shebang (or a first-line directive such as `# shellcheck shell=bash`, or
  at the top when there is none), one blank line, the `##` header block, one blank line, then the
  code.
- YAML (and TOML): a comment on a field goes on the line(s) directly above it, at the field's
  indent; no trailing comment on the field's line.
- Every behavior change comes with a test under `tests/source/` (real source) or `tests/chezmoi/`
  (chezmoi behavior the design relies on).
- Update README.md when a flag or a known issue changes, CONTRIBUTING.md when the layout or a
  helper changes.
- In docs, use the terms of README.md (Terminology) as written there, one meaning each
  (`dependencies installer`, not `installer`). A new term goes there first.
- Commit messages follow conventional commits. Commit and push only when the owner asks.
