# Contributing

How to work on this repository: set up, layout, data model, tests, linters and CI. Terms follow
[README, Terminology](README.md#terminology): use them as written there. Rules for agents (and a
short checklist for people): [AGENTS.md](AGENTS.md).

## Getting started

### Safety first

This repository is sandbox-only for now, behind a temporary [host guard](README.md#host-guard).
Run chezmoi only through the behavior suite, the source suite or inside a sandbox container,
never against your real home, `~/.config/chezmoi` or `~/.local/share/chezmoi`. Never create the
sandbox marker on a real machine.

### Prerequisites

- git, bash, zsh.
- [mise](https://mise.jdx.dev): installs chezmoi and the linters, runs the mise tasks.
- [docker](https://www.docker.com): the sandbox container.
- uv (or pipx) and node, from your global mise config or `PATH`: mise needs them for yamllint
  (`pypi`) and markdownlint-cli (`npm`).

### Set up

```shell
git clone git@github.com:kc-workspace/dotfiles.git
cd dotfiles
mise install   # chezmoi and the linters, at the versions in .mise/config.toml
```

### First run

```shell
bash tests/chezmoi/run-all.sh           # behavior suite
bash tests/source/run-all.sh            # source suite
mise run linters                        # the four CI linters
mise run sandbox:start alpine --apply   # try it in a sandbox container
mise run sandbox:stop
```

### Daily loop

1. Branch from `main`. The legacy v1 dotfiles are on the branch `v1`; v2 work never goes there.
2. Edit on the host. The sandbox container syncs changes within a second.
3. In the sandbox container: `chezmoi diff && chezmoi apply`, then `kdf-verify.sh`.
4. Add or update tests in the source suite or the behavior suite.
5. Run both suites and `mise run linters` on the host.
6. Run the source suite in a sandbox container (the apply path) when the change touches data,
   templates or any managed target:

   ```shell
   mise run sandbox:start alpine --apply </dev/null
   docker exec kdf-sandbox-alpine-docker bash .local/share/chezmoi/tests/source/run-all.sh
   ```

7. Update README.md when a feature flag or a known issue changes, this file when the layout or a
   template helper changes.
8. Commit with [conventional commits](https://www.conventionalcommits.org), signed.

## Repository layout

### Root files

- `.chezmoiroot`: `home`, the source directory.
- `.chezmoiversion`: the pinned chezmoi version. Keep equal to `.mise/config.toml`.
- `.editorconfig`: editor whitespace rules.
- `.gitignore`: files git leaves out.
- `.mega-linter.yml`: the only place for MegaLinter settings (CI job `lint`).
- `.markdownlintignore`: files markdownlint skips (`CHANGELOG.md`). Read at the root.
- `AGENTS.md`: rules for coding agents.
- `CHANGELOG.md`: generated, not linted.
- `LICENSE`: the license.

### .github/

- `workflows/main.yaml`: CI, jobs `lite`, `full`, `lint` (see [CI](#ci)).
- `workflows/release.yaml`: the release workflow, jobs `prepare`, `image`, `release` (see
  [Release workflow](#release-workflow)).
- `actions/resolve-version/`: the next calendar version from the git tags (`resolve-version.sh`).
- `cliff.toml`: git-cliff config of the release notes and `CHANGELOG.md`.
- `linters/`: linter configs, MegaLinter's default place:
  - `.yamllint.yml`: the YAML rules of AGENTS.md.
  - `.markdownlint.yaml`: markdown style (100 columns).
- `dependabot.yml`: updates of the pinned actions and of the base images in `docker/`.
- `mergify.yml`: labels, reviewer and merge queue rules.

### .mise/

- `config.toml`: tools and their versions (chezmoi, linters). No root `mise.toml`.
- `tasks/<group>/<name>.sh`: mise tasks, run as `mise run <group>:<name>`.
  - `sandbox/start.sh`, `sandbox/stop.sh`: start and stop a sandbox container.
  - `linters/_default.sh`: all four linters (`mise run linters`).
  - `linters/<linter>.sh`: one linter.
  - `linters/pins.sh`: checks the MegaLinter pins (see [Linters](#linters)).
- `lib/<group>.sh`: code mise tasks share, sourced (`linters.sh`, `sandbox.sh`).

### docker/

`debian.Dockerfile` (ubuntu, debian) and `alpine.Dockerfile`, each with its
`<name>.Dockerfile.dockerignore`, built with the repository root as context. Only the OS block
differs: everything from `## ---- shared ----` on is the same in both. Three targets:

- `base`: the OS, user `kamontat` with sudo, chezmoi. Nothing applied.
- `sandbox`: `base` plus the sandbox marker, for a sandbox container.
- `release`: `base` plus the source directory, for the dotfiles image. No sandbox marker, so its
  `chezmoi init --apply` line stays commented out until the host guard is removed.

`docker-bake.hcl` builds the `release` target of each distro for `linux/amd64` and `linux/arm64`:

```shell
docker buildx bake --file docker/docker-bake.hcl alpine --set alpine.platform=linux/arm64 --load
```

### docs/

- `REDESIGN.md`: the v2 design, with sections not built yet.
- `SANDBOX.md`: the sandbox container guide.
- `data-v1.yaml`: the v1 data, the reference for feature flags still to build.

### tests/

- `chezmoi/`: the behavior suite, on a temp source directory
  ([README](tests/chezmoi/README.md)).
- `source/`: the source suite, on a copy of the real source directory.
- `*/lib.sh`: shared setup and the `cz` function (chezmoi on isolated folders).
- `*/run-all.sh`: runs every numbered test of the suite.

### home/: the source directory

- `.chezmoi.yaml.tmpl`: the config template. Host guard, then the init answers.
- `.chezmoiignore`: host guard (`**` without the sandbox marker), `validateAll`. A managed
  target of a disabled flag is not ignored here: its template calls `abortEmpty` (see
  [Add a feature flag](#add-a-feature-flag)).
- `dot_zshrc.tmpl`: `~/.zshrc` (`shell/zsh`), built from flag content.
- `dot_gitconfig.tmpl`: `~/.gitconfig` (`vcs/git`).
- `dot_local/bin/executable_kdf-verify.sh.tmpl`: the kdf command `kdf-verify.sh`.
- `dot_local/bin/dot_kdf-utils/`: `~/.local/bin/.kdf-utils/*.sh`, shell helpers the kdf commands
  source.
- `dot_local/share/kdf/`: script state files, one per chezmoi script:
  - `directories.txt.tmpl`: the project folders of the enabled project folder flags.
  - `dependencies-<dependencies installer>.<ext>.tmpl`: packages per dependencies installer
    (`brew` `.Brewfile`, `apt` and `apk` `.txt`, `mise` `.toml`).
- `.chezmoiscripts/`: chezmoi scripts. Each keeps a hash of its script state file plus the
  commands.
  - `run_onchange_after_directories.sh.tmpl`: the directories script.
  - `run_onchange_after_dependencies-<dependencies installer>.sh.tmpl`: the dependencies scripts.
- `.featureFlags/<namespace>/<name>/`: flag content and the flag verify file (`_verify.tmpl`;
  a leading `_` is reserved, not flag content). Flat, no sub-folders.
- `.chezmoidata/`: the data layers and definitions:
  - `_definitions/profiles.yaml`: profile names, their profile variants, the default profile
    variant.
  - `_definitions/platforms.yaml`: dependencies installers per platform, in the order install
    method `true` tries them.
  - `_definitions/featureFlags/<namespace>.yaml`: flag definitions, one file per namespace.
  - `_base.yaml`: the `_base` data layer.
  - `dynamic/<platform>.yaml`: the `_dynamic.<platform>.<profile name>` and
    `_dynamic.<platform>.<profile>` data layers.
- `.chezmoitemplates/`: logic only:
  - `cdata/featureFlags/helpers/`: `get`, `list`, `isEnabled`, `value`, `setting`, `spec`,
    `content`, `verify`, `validateAll`.
  - `cdata/settings/helpers/`: `platform`, `profileName`, `variant`, `get`.
  - `cdata/directories/helpers/`: `path`, `list`, `render`.
  - `cdata/dependencies/helpers/`: `method`, `list`, `locations`, and one per
    dependencies installer (`brew`, `apt`, `apk`, `mise`).
  - `cdata/*/internal/`: internal templates. Only these and `validateAll` read data layers.
  - `zshrc/helpers/`: `h1`, `h2`, `h3` headings of `~/.zshrc`.
  - `scripts/helpers/log`: the `log` function of a chezmoi script; every step prints
    `[kdf <script>] <message>`.

## Data model

### Config template

`home/.chezmoi.yaml.tmpl` runs on `chezmoi init`:

1. Fails without the sandbox marker.
2. Reads `.chezmoidata` itself (not in `.` during `init`, behavior suite test 04).
3. Asks the init answers `platform`, `profile` (profile name), `variant` (profile variant), once
   each, with detected or default values.
4. Fails when the data layer `_dynamic.<platform>.<profile>` does not exist.
5. Saves the init answers in `chezmoi.yaml` under `data._overrides.settings`.

Without a TTY, `--promptDefaults` takes the defaults and `--promptString` sets init answers.
Change a saved init answer with `--prompt --promptString "variant=lite"` (behavior suite tests 06,
07). Invalid values fail with the allowed list.

### Data layers

Later wins: flag spec defaults < `_base` < `_dynamic.<platform>.<profile name>` <
`_dynamic.<platform>.<profile>` < `_overrides`. Maps merge per key, nested maps too; scalars and
lists are replaced. Flag settings merge per setting name, and a later data layer replaces each
flag setting as a whole, a map too. Inside one data layer chezmoi has already merged maps deep
(several data files of the layer; `_overrides` in `chezmoi.yaml` and `--override-data`), so a map
flag setting set twice there is the union of both. Every profile name and profile key of a
platform stays in `dynamic/<platform>.yaml`, even when empty: `chezmoi init` fails for a profile
without its data layer.

### Feature flags

A flag definition, then a data layer that sets the feature flag:

```yaml
## home/.chezmoidata/_definitions/featureFlags/<namespace>.yaml
_definitions:
  featureFlags:
    shell/zsh:
      description: Core zsh config (~/.zshrc)
      ## feature flags that must be enabled when this one is
      requires: []
      ## flag spec, only here: type, default and choices of the flag value and each flag setting
      spec:
        value:
          type: bool
          default: false
        settings:
          keymap:
            type: str
            default: auto
            ## map choices: each allowed value with its data
            choices:
              auto: {}
              vi:
                bindkey: -v
          ## the setting name history.size, in the setting group history
          history.size:
            type: int
            default: 1000
          paths:
            type: list
            items: str
            default: []
          title.mode:
            type: str
            default: path
            ## list choices: the allowed values
            choices: [none, path]

## home/.chezmoidata/_base.yaml, dynamic/<platform>.yaml, or _overrides in chezmoi.yaml
_base:
  featureFlags:
    shell/zsh:
      value: true
      settings:
        history.size: 5000
```

Feature flag rules:

- Name: `<namespace>/<name>`, lowercase letters, digits, `-`. Also a folder name.
- Namespace: a topic (`shell/zsh`) or a group (`kamontat/git`, `smartertravel/aws`).
- Add a flag definition only when something reads the feature flag.
- Flag value: boolean, integer or string. A disabled flag has `false`, `0` or `""`.
- An integer stays an integer (`2.0` is `2`); `2.5` fails.
- Flag setting: a scalar, a list of scalars, or a map of scalars (keys without a dot).
- Setting name: 1 to 3 parts joined by a dot (`history.size`); the parts before the last are its
  setting group. The same dotted name in the flag spec, every data layer and `helpers/setting`,
  never a nested map. A setting name is never also a setting group (`title` and `title.mode`).
- A flag setting keeps its declared type in every data layer; list and map items their `items`.
- Plural names for lists (`paths`), singular for one value (`keymap`).
- A choice is a string flag setting with named values in the flag spec, not a boolean.

Flag spec rules:

- Only in the flag definition; a data layer that sets it fails. It is required.
- `spec.value`: `type` (`bool`, `int`, `str`), `default`, optional `choices`.
- `spec.settings.<setting name>`: a flag setting (`type`: `bool`, `int`, `str`, `list`, `map`;
  `default`; `choices` for `int` and `str`; `items` for `list` and `map`, required).
- `choices` is a list of allowed values of the type, or a map from allowed value to fixed data.
- Map choices need `type: str` (map keys are strings).
- Empty choices (`[]`, `{}`) fail. Disabled values are never listed. The defaults must be
  allowed.

The render fails, naming the feature flag and the data layer, when:

- the feature flag has no flag definition;
- the flag value is not a scalar, or a list holds a non-scalar;
- a setting name is not in `spec.settings` (a nested map is not a setting name);
- a key of a map flag setting has a dot;
- a flag setting, or an item of it, has another type than its flag spec;
- a value is outside its flag spec, or the flag spec is malformed;
- an enabled flag `requires` a disabled flag.

### Data files

- Block YAML for maps. `{}` only for an empty map.
- Flow list (`[a, b]`) only when short: scalars, one line, at most 100 columns.
- A comment goes on the line(s) above its field, never at the end of the line.

## Template helpers

### Rules

- Templates and `.chezmoiignore` read feature flags and settings only through template helpers.
- No hard-coded platform, profile name or profile variant checks: use `cdata/settings/helpers/`.
- One explicit `if` block per feature flag; never loop over the feature flag list.
- One helper call per file: a template that joins flag content calls the helper once for each
  file, with its name written out (`"name" "general-alias"`), never in a `range` over a list of
  names (`tests/source/02-feature-flags.sh`).
- Every template helper takes `(dict "context" . ...)`.
- A template helper starts with a TSDoc-style doc comment (a summary, then `@internal`,
  `@remarks`, `@param`, `@returns`, `@throws`, `@see`, `@example` in that order), a blank line,
  then code. The full format is in [AGENTS.md](AGENTS.md#templates), checked by
  `tests/source/13-helper-docs.sh`:

  ```gotemplate
  {{- /*
    Is the feature flag enabled? Disabled when its value is false, 0 or "".

    @param {map} context - the chezmoi template data (`.`)
    @param {string} flag - flag name, `<namespace>/<name>` ("shell/zsh")
    @returns {json} `true` / `false`: pipe to fromJson
    @example
      {{ if includeTemplate "cdata/featureFlags/helpers/isEnabled" (dict "context" . "flag" "shell/zsh") | fromJson }}
        ...
      {{ end }}
  */ -}}
  ```

- Template helpers that return JSON are piped to `fromJson`. Integers come back as `int64`
  (`until`, `repeat` need `(int $n)`).

### Usage

```text
{{ $flag := dict "context" . "flag" "shell/zsh" }}
{{ if includeTemplate "cdata/featureFlags/helpers/isEnabled" $flag | fromJson }}...{{ end }}
{{ $zsh := includeTemplate "cdata/featureFlags/helpers/get" $flag | fromJson }}  {{/* .enabled .value .settings .requires .spec */}}
{{ range includeTemplate "cdata/featureFlags/helpers/list" (dict "context" . "enabled" true) | fromJson }}{{ .name }}{{ end }}
{{ $value := includeTemplate "cdata/featureFlags/helpers/value" $flag | fromJson }}
{{ $size := includeTemplate "cdata/featureFlags/helpers/setting" (dict "context" . "flag" "shell/zsh" "key" "history.size" "type" "integer") | fromJson }}
{{ with includeTemplate "cdata/featureFlags/helpers/spec" (dict "context" . "flag" "tools/neovim" "key" "value") }}{{ $data := fromJson . }}{{ end }}
{{ includeTemplate "cdata/featureFlags/helpers/content" (dict "context" . "flag" "shell/zsh" "name" "general-history") }}
{{ includeTemplate "cdata/featureFlags/helpers/verify" (dict "context" . "flag" "shell/zsh") }}

{{ includeTemplate "cdata/settings/helpers/platform" (dict "context" .) }}
{{ includeTemplate "cdata/settings/helpers/profileName" (dict "context" .) }}
{{ includeTemplate "cdata/settings/helpers/variant" (dict "context" .) }}
{{ $x := includeTemplate "cdata/settings/helpers/get" (dict "context" . "key" "a.b" "default" 1) | fromJson }}

{{ $dir := includeTemplate "cdata/directories/helpers/path" (dict "context" . "flag" "kamontat/directory") | fromJson }}
{{ range includeTemplate "cdata/directories/helpers/list" (dict "context" .) | fromJson }}{{ .flag }} {{ .path }}{{ end }}
{{ includeTemplate "cdata/directories/helpers/render" (dict "context" .) }}

{{ $method := includeTemplate "cdata/dependencies/helpers/method" (dict "context" . "flag" "tools/neovim") | fromJson }}
{{ range includeTemplate "cdata/dependencies/helpers/list" (dict "context" . "installer" "apk") | fromJson }}{{ .flag }} {{ .name }}{{ end }}
{{ includeTemplate "cdata/dependencies/helpers/apk" (dict "context" .) }}
```

### Feature flag template helpers

- `get`: the resolved feature flag (`.enabled .value .settings .requires .spec`). `.settings` is
  flat, keyed by setting name: `index $flag.settings "history.size"`, not `.settings.history.size`
  (or use `setting`).
- `isEnabled`, `value`: whether it is an enabled flag, its flag value.
- `setting`: one flag setting by setting name (`history.size`); `type` (`boolean`, `integer`,
  `string`, `list`, `map`, or the flag spec names `bool`, `int`, `str`) makes it fail on another
  type.
- `spec`: fixed data of the current choice from map `choices` in the flag spec. Empty for list
  `choices` or a disabled flag. Fails when the key has no `choices`.
- `content`: one file of flag content, `home/.featureFlags/<namespace>/<name>/<file>`:
  - `<file>.tmpl` is rendered; `<file>.txt` or `<file>` is included as is.
  - Empty for a disabled flag.
  - `"optional" true`: a missing file renders nothing.
  - Refuses a name with a leading `_` (reserved: `_verify`).
- `verify`: the `kdf-verify.sh` block of one feature flag: a group line, then the checks of its
  flag verify file (`_verify.tmpl`), or a note (no flag verify file, or disabled).
- `list`: every feature flag with a flag definition, sorted; `"enabled"` keeps enabled or
  disabled flags only.
- `validateAll`: checks every feature flag entry of every data layer. Called once from
  `.chezmoiignore`, so `apply`, `diff`, `status`, `managed` fail on a bad entry.

### Settings template helpers

- `platform`, `profileName`, `variant`: the init answers, as plain strings.
- `get`: `settings.<key>` through the data layers, with a default.

### Directories template helpers

- `path`: `{"path": "<project root>/<name>", "shortName": "..."}` of one project folder flag.
  - Project root segments and `name`: letters, digits, `.`, `_`, `-`; not `.` or `..`.
  - `shortName`: lowercase letters and digits.
  - Anything else fails the render (the zsh title and the script state file need safe names).
- `list`: `[{"flag", "path"}]` of enabled project folder flags, fixed order.
- `render`: the lines of `directories.txt` (`<project folder>  # flag: <flag>`).

### Dependencies template helpers

- `method`: the install method of one install flag on this platform (`true` resolved, `""` for a
  disabled flag).
- `list`: `[{"flag", "name", "extrepo"}]` for one dependencies installer, fixed order.
- `locations`: known install paths of a command, as shell words.
- `<dependencies installer>`: the lines of that dependencies installer's script state file.

## Chezmoi scripts and script state files

`chezmoi diff` shows a changed `run_onchange_` chezmoi script as a whole new file (behavior suite
test 13). So each chezmoi script writes its data to its own script state file under
`~/.local/share/kdf/`, which gives a real `+`/`-` diff. The script state file is named after the
chezmoi script without `run_`, `once_`, `onchange_`, `before_`, `after_` and `.tmpl` (the
directories script writes `directories.txt`).

A chezmoi script and its script state file render from one template helper, so they cannot
disagree. The chezmoi script keeps only a `sha256sum` of that data (so it runs again when the data
changes) plus the commands. Every chezmoi script is `after_`, so the script state files exist
first.

## Installs

The flag value of an install flag is its install method: `true` picks the first dependencies
installer of the platform that the install flag supports, a string names one. Its flag spec has
`value.type: str`, and `value.choices` maps each install method to the package (a name, or a map
with `name` and, for `apt`, `extrepo`). To exclude an install method on a platform, give it
`excludePlatforms` and `excludeReason`: `true` skips it there, and naming it fails with the reason.

The render fails when:

- the install method is not in `spec.value.choices`;
- it is not a dependencies installer of the platform, or `true` finds none;
- the install method is `mise` and `tools/mise` is a disabled flag;
- the dependencies installer has no dependencies script yet (`zinit`).

Dependencies scripts run in name order: `dependencies-apk`, `-apt` and `-brew` sort before
`-mise`, which sorts before `-zinit`, so the system dependencies installer always runs first. A new
dependencies installer must keep this (`tests/source/11-installs.sh`). Each dependencies script
installs only what is missing:

- `apk`: `apk info -e`, then `apk add`.
- `apt`: `dpkg-query`, then `apt-get update`, `extrepo enable`, `apt-get install`.
- `brew`: `brew bundle install --no-upgrade` (Homebrew is installed before chezmoi).
- `mise`: `mise use --global <tool>@latest`, with the XDG folders `~/.zshrc` exports.

The `mise` dependencies script looks for `mise` on `PATH`, then in the Homebrew prefixes and
`~/.local/bin`.

## Add a feature flag

1. Add its flag definition to `home/.chezmoidata/_definitions/featureFlags/<namespace>.yaml`:
   description and a flag spec: the flag value and every flag setting with its type and default,
   choices where a choice has named values. `_example.yaml` next to it shows every form, all
   commented out.
2. Enable it in `_base.yaml` or `dynamic/<platform>.yaml`.
3. Put its flag content in `home/.featureFlags/<namespace>/<name>/`, files grouped by prefix
   (`general-alias.tmpl`). Add the managed target under the source directory, reading the feature
   flag through template helpers.
4. Render the managed target empty while it is a disabled flag: `{{ abortEmpty }}` at the top of
   its template, so chezmoi writes no file, removes an existing one and does not run a script
   (`tests/chezmoi/14-abort-empty.sh`). Only when `abortEmpty` cannot do it (a folder, a target
   that must stay as it is), add a line in the sandbox-marker branch of `home/.chezmoiignore`.
5. Add tests to the source suite (see `04-shell-zsh.sh`).
6. Add its line to `home/dot_local/bin/executable_kdf-verify.sh.tmpl`, in flag name order:
   `{{ includeTemplate "cdata/featureFlags/helpers/verify" (dict "context" . "flag" "<flag>") }}`.
   Add its flag verify file, `home/.featureFlags/<namespace>/<name>/_verify.tmpl`, and its cases
   in `tests/source/06-apply-verify.sh`:
   - bash, using `kdf_check <name> <expected> <actual>`, `kdf_skip <name> <reason>`,
     `kdf_note <text>`;
   - never `exit`, `return` or `set -e`;
   - prefix variables and functions with the feature flag name (`zsh_rc`).
7. Document it in README.md, [Features](README.md#features).

### Extra steps by kind

- Install flag:
  - define `spec.value` with `type: str` and map `choices`;
  - add its `if` block to `cdata/dependencies/helpers/list`;
  - flag verify file: the command is on `PATH` (or `mise which`), the script state file lists it.
- New dependencies installer:
  - template helper `cdata/dependencies/helpers/<dependencies installer>`, script state file,
    dependencies script;
  - `abortEmpty` in both templates while no enabled flag uses it;
  - keep the dependencies script order.
- Project folder flag:
  - `requires: [config/directories]`, flag settings `name` and `shortName`;
  - its `if` block in `cdata/directories/helpers/list`;
  - its title prefix in `home/.featureFlags/shell/zsh/general-title.tmpl`;
  - its own flag verify file.

## Conventions

### Comments

- `{{/* */}}`: internal notes about the source directory. Not installed.
- `##`: documentation. Installed with the managed target.
- `#`: commented-out code and tool directives only.

### File header

After the shebang (or a first-line directive): one blank line, the `##` header block, one blank
line, then the code.

### Versions

Calver. `.chezmoiversion` and `.mise/config.toml` pin the same chezmoi.

### mise

mise tasks are `.sh` files in `.mise/tasks/`, shared code is in `.mise/lib/`. No root
`mise.toml`, no `scripts/` folder.

### Git

Conventional commits, signed commits and tags. Pull requests go into `main`.

## Tests

### Run

```shell
bash tests/chezmoi/run-all.sh                 # behavior suite
bash tests/chezmoi/08-prompt-gated-by-flag.sh # one behavior suite test
bash tests/source/run-all.sh                  # source suite
```

Both suites use an isolated temp source directory, destination, config and state, so they are
safe on any machine. On the host the sandbox marker is missing and the apply path is skipped; run
it in a sandbox container. Every behavior change comes with a test.

### Behavior suite

Pins the chezmoi behavior this repository relies on (merge order, `init` data, prompts, verify).
Each test, and what to do when one fails, is in
[`tests/chezmoi/README.md`](tests/chezmoi/README.md).

### Source suite

- `01-host-guard.sh`: without the sandbox marker nothing is managed (with it: the opposite).
- `02-feature-flags.sh`: feature flag template helpers, data layers, types, every validation
  failure.
- `03-settings.sh`: settings template helpers.
- `04-shell-zsh.sh`: `~/.zshrc` per flag setting, `zsh -n`, title prefixes, mise activation.
- `05-data-resolves.sh`: every data layer valid; every feature flag resolves for every profile.
- `06-apply-verify.sh`: `kdf-verify.sh`, every check passing and failing.
- `07-vcs-git.sh`: `~/.gitconfig` keys and flag settings.
- `08-ci-linters.sh`: workflow triggers, jobs, MegaLinter setup, linter mise tasks, mise layout.
- `09-directories.sh`: project folder flags, their script state file, the directories script.
- `10-docker.sh`: Dockerfiles, shared section, sandbox marker only in `sandbox`, the `release`
  target, `docker-bake.hcl`.
- `11-installs.sh`: install flags, dependencies installers, install methods, script state files,
  dependencies scripts.
- `12-release.sh`: the release workflow (triggers, publish switch, registries, tags), the next
  calendar version on temp git repositories, the dependabot docker folder.
- `13-helper-docs.sh`: the doc comment of every template helper (summary, tags and their order,
  width).

### kdf-verify.sh

Rendered from `home/dot_local/bin/executable_kdf-verify.sh.tmpl`; its report helpers (sections,
PASS / FAIL / SKIP lines, colors) are in `home/dot_local/bin/dot_kdf-utils/report.sh`. It calls
chezmoi only for its version, so it works after `--purge-binary`. It checks the shape of each
managed target, not a byte match (CI runs `chezmoi verify` for that), and refuses to run without
the sandbox marker.

## CI

`.github/workflows/main.yaml` runs on `ubuntu-latest` for pull requests into, and pushes to,
`main`. It has three jobs:

- `lite`: a pull request, profile `actions/lite`. Required check.
- `full`: a push, profile `actions/full`. Required check.
- `lint`: every run, MegaLinter. Not required.

The job that does not match the event is skipped, which counts as passed. Keep the job names.

Steps of `lite` and `full`:

1. Install zsh and chezmoi (`.chezmoiversion`); fix `/usr/share/zsh` modes.
2. Both suites without the sandbox marker (host guard holds).
3. `sudo touch /etc/kdf-sandbox`: the CI runner now has the sandbox marker.
4. The source suite again (the apply path runs).
5. `chezmoi init --apply --force` on the CI runner's home (no `--purge-binary`).
6. `chezmoi verify --exclude scripts`: every managed target equals the source directory.
7. `~/.local/bin/kdf-verify.sh` with the `KDF_VERIFY_EXPECT_*` of the job.

Rehearse a workflow change before pushing:

```shell
mise run linters
mise run sandbox:start ubuntu actions --apply </dev/null
docker exec kdf-sandbox-ubuntu-actions chezmoi verify --exclude scripts
docker exec -e KDF_VERIFY_EXPECT_PLATFORM=linux/ubuntu -e KDF_VERIFY_EXPECT_PROFILE_NAME=actions \
  -e KDF_VERIFY_EXPECT_PROFILE_VARIANT=lite kdf-sandbox-ubuntu-actions .local/bin/kdf-verify.sh
mise run sandbox:stop ubuntu actions
```

## Release workflow

`.github/workflows/release.yaml` builds the dotfiles image of each distro and makes the release.

- Triggers: pull requests into `main` (build only), every Monday 01:00 UTC, and by hand
  (`workflow_dispatch`).
- Versions: calendar versioning, git tag `v<YYYY>.<M>.<N>`, `N` counting releases in the month
  from 0.

Jobs:

1. `prepare`: resolves the next version (`.github/actions/resolve-version`) and the publish
   switch.
2. `image`: one run per distro of the bake workflow of
   [docker/github-builder](https://github.com/docker/github-builder) (target `release`, native
   amd64 and arm64 runners). Pushes to `ghcr.io/kc-workspace/dotfiles` and `kamontat/dotfiles`
   only when the publish switch says so. Tags: README, [Dotfiles image](README.md#dotfiles-image).
3. `release`: only when the publish switch says so. Release note with git-cliff, git tag and
   GitHub release (`gh release create`), then `CHANGELOG.md` prepended and pushed to `main`.

The publish switch is `enabled=false` in the step "Decide publish" of `prepare`. With
`enabled=true`, a run on `main` that is not a pull request pushes and releases. Turn it on only
together with the host guard removal and the uncommented apply of the `release` target.

Secrets the release workflow needs once the publish switch is on:

- `DH_USERNAME`, `DH_TOKEN`: Docker Hub login for `kamontat/dotfiles`.
- `GH_TOKEN`: a user allowed to bypass the `main` ruleset, to push `CHANGELOG.md`.
- `GITHUB_TOKEN` (automatic): GitHub Container Registry login, the GitHub release.

## Linters

### Run

```shell
mise run linters            # all four; status 1 when any fails, each still runs
mise run linters:yamllint   # one: actionlint, shellcheck, yamllint, markdownlint
mise run linters:pins       # MegaLinter pins (needs GitHub and docker)
```

### Linters and configs

- actionlint: `.github/workflows/*`, plus shellcheck on every `run:`. Defaults.
- shellcheck: `*.sh`, `*.bash`, `*.dash`, `*.ksh`. Defaults, `--external-sources`.
- yamllint: `*.yml`, `*.yaml`. `.github/linters/.yamllint.yml`.
- markdownlint: `*.md` less `.markdownlintignore`. `.github/linters/.markdownlint.yaml`.
- Go templates (`*.tmpl`) are not linted.

### Rules

Fix what a linter reports. Turn a rule off for the whole repository in its config, with the reason
above it; an inline directive is for one line or one file, with its reason next to it. MegaLinter
settings live only in `.mega-linter.yml`, never as `env:` or `with:` in the workflow.

### Pins

`.mise/config.toml` pins the linter versions of the MegaLinter image CI runs. Two checks keep them
in step: `tests/source/08-ci-linters.sh` (the config names the action's tag) and `linters:pins`,
the first step of `lint` (commit, image and versions match). When Dependabot moves the action,
update the tag and versions in `.mise/config.toml`; the image prints them:

```shell
docker run --rm --entrypoint sh ghcr.io/oxsecurity/megalinter-documentation:v10.2.0 -c \
  'actionlint -version; shellcheck --version; yamllint --version; markdownlint --version'
```

## References

- chezmoi: <https://www.chezmoi.io>
- Template functions:
  - text/template: <https://pkg.go.dev/text/template>
  - sprig: <https://masterminds.github.io/sprig/>
  - chezmoi: <https://www.chezmoi.io/reference/templates/functions/>
- `.chezmoidata` format: <https://www.chezmoi.io/reference/special-files/chezmoidata-format/>
- mise: <https://mise.jdx.dev>
- MegaLinter: <https://megalinter.io>
