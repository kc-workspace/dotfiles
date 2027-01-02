# Contributing

Set up, layout, data model, tests, linters and CI. Terms:
[README, Terminology](README.md#terminology), as written there. Rules for agents (and a checklist
for people): [AGENTS.md](AGENTS.md).

## Getting started

### Safety first

Sandbox-only for now, behind a temporary [host guard](README.md#host-guard). Run chezmoi only
through the two suites or in a sandbox container, never against your real home,
`~/.config/chezmoi` or `~/.local/share/chezmoi`. Never create the sandbox marker on a real machine.

### Prerequisites

- git, bash, zsh.
- [mise](https://mise.jdx.dev): installs chezmoi and the linters, runs the mise tasks.
- [docker](https://www.docker.com): the sandbox container.
- uv (or pipx) and node, from your global mise config or `PATH`: mise installs yamllint (`pypi`)
  and markdownlint-cli (`npm`) with them.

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
mise run sandbox:stop alpine            # by target: no target stops every sandbox
```

### Daily loop

1. Branch from `main` (the legacy v1 dotfiles live on `v1`; no v2 work there).
2. Edit on the host; the sandbox container syncs within a second.
3. In the sandbox container: `chezmoi diff && chezmoi apply`, then `kdf-verify.sh`.
4. Add or update tests in the source suite or the behavior suite.
5. Run both suites and `mise run linters` on the host.
6. When the change touches data, templates or a managed target, run the source suite in a
   sandbox container (the apply path):

   ```shell
   mise run sandbox:start alpine --apply </dev/null
   docker exec kdf-sandbox-alpine-docker bash .local/share/chezmoi/tests/source/run-all.sh
   ```

7. Update README.md for a feature flag or known issue change, this file for a layout or template
   helper change.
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
`<name>.Dockerfile.dockerignore`; the build context is the repository root. Only the OS block
differs: from `## ---- shared ----` on both are the same. Three targets:

- `base`: the OS, user `kamontat` with sudo, chezmoi. Nothing applied.
- `sandbox`: `base` plus the sandbox marker, for a sandbox container.
- `release`: `base` plus the source directory, for the dotfiles image. No sandbox marker, so its
  `chezmoi init --apply` stays commented out until the host guard goes.

`docker-bake.hcl` builds the `release` target of each distro for `linux/amd64` and `linux/arm64`:

```shell
docker buildx bake --file docker/docker-bake.hcl alpine --set alpine.platform=linux/arm64 --load
```

### docs/

- `REDESIGN.md`: the v2 design, with sections not built yet.
- `SANDBOX.md`: the sandbox container guide.
- `WORKFLOW.md`: how work is done here: an orchestrator, a developer and a tester agent in Orca.
- `data-v1.yaml`: the v1 data, the reference for feature flags still to build.

### tests/

- `chezmoi/`: the behavior suite, on a temp source directory
  ([README](tests/chezmoi/README.md)).
- `source/`: the source suite, on a copy of the real source directory.
- `*/lib.sh`: shared setup and the `cz` function (chezmoi on isolated folders).
- `*/run-all.sh`: runs every numbered test of the suite.

### home/: the source directory

- `.chezmoi.yaml.tmpl`: the config template. Host guard, then the init answers.
- `.chezmoiignore`: host guard (`**` without the sandbox marker) and `validate`. Targets of
  disabled flags use `abortEmpty` instead ([Add a feature flag](#add-a-feature-flag)).
- `dot_zshrc.tmpl`: `~/.zshrc` (`shell/zsh`), built from flag content.
- `dot_gitconfig.tmpl`: `~/.gitconfig` (`vcs/git`).
- `dot_local/bin/executable_kdf-verify.sh.tmpl`: the kdf command `kdf-verify.sh`.
- `dot_local/bin/dot_kdf-utils/`: `~/.local/bin/.kdf-utils/*.sh`, shell helpers of the kdf
  commands.
- `dot_local/share/kdf/`: script state files, one per chezmoi script:
  - `directories.txt.tmpl`: the project folders of the enabled project folder flags.
  - `dependencies-<dependencies installer>.<ext>.tmpl`: packages per dependencies installer
    (`brew` `.Brewfile`, `apt` and `apk` `.txt`, `mise` `.toml`).
- `.chezmoiscripts/`: chezmoi scripts, each its script state file's hash plus the commands.
  - `run_onchange_after_directories.sh.tmpl`: the directories script.
  - `run_onchange_after_dependencies-<dependencies installer>.sh.tmpl`: the dependencies scripts.
- `.featureFlags/<namespace>/<name>/`: flag content and the flag verify file (`_verify.tmpl`,
  reserved `_` name). Flat, no sub-folders.
- `.chezmoidata/`: the data layers and definitions:
  - `_definitions/profiles.yaml`: profile names, their profile variants and default.
  - `_definitions/platforms.yaml`: dependencies installers per platform, in the order install
    method `true` tries them.
  - `_definitions/featureFlags/<namespace>.yaml`: flag definitions, one file per namespace;
    `_example.yaml`: every form, commented out.
  - `_base.yaml`: the `_base` data layer.
  - `dynamic/<platform>.yaml`: the `_dynamic.<platform>.<profile name>` and
    `_dynamic.<platform>.<profile>` data layers.
- `.chezmoitemplates/`: logic only (helper names: [Templates in AGENTS.md](AGENTS.md#templates)):
  - `cdata/featureFlags/helpers/`: `getObj`, `getVal`, `getSetting`, `getSpec`, `getFile`,
    `getEnabledFile`, `getDisabledFile`, `getVerifyFile`, `isEnabled`, `isDisabled`, `list`,
    `validate`.
  - `cdata/settings/helpers/`: `getPlatform`, `getProfile`, `getVariant`, `getVal`.
  - `cdata/directories/helpers/`: `getPath`, `list`, `render`.
  - `cdata/dependencies/helpers/`: `getMethod`, `getLocations`, `list`, and one per
    dependencies installer (`renderBrew`, `renderApt`, `renderApk`, `renderMise`).
  - `cdata/*/internal/`: internal templates. Only these and `validate` read data layers.
  - `zshrc/helpers/`: `h1`, `h2`, `h3` headings of `~/.zshrc`.
  - `scripts/helpers/log`: the `log` function of chezmoi scripts (`[kdf <script>] <message>`).

## Data model

### Config template

`home/.chezmoi.yaml.tmpl` runs on `chezmoi init`:

1. Fails without the sandbox marker.
2. Reads `.chezmoidata` itself (not in `.` during `init`, behavior suite test 04).
3. Asks the init answers `platform`, `profile` (profile name), `variant` (profile variant), once
   each, with detected or default values.
4. Fails when the data layer `_dynamic.<platform>.<profile>` does not exist.
5. Saves the init answers in `chezmoi.yaml` under `data._overrides.settings`.

Without a TTY: `--promptDefaults` takes the defaults, `--promptString` sets init answers. Change a
saved one with `--prompt --promptString "variant=lite"` (behavior suite tests 06, 07). An invalid
value fails with the allowed list.

### Data layers

Later wins: flag spec defaults < `_base` < `_dynamic.<platform>.<profile name>` <
`_dynamic.<platform>.<profile>` < `_overrides`.

- Maps merge per key, nested too; scalars and lists are replaced.
- Flag settings merge per setting name; a later data layer replaces a flag setting whole, maps
  too.
- Inside one data layer chezmoi merges maps deep first (its data files; `_overrides` in
  `chezmoi.yaml` plus `--override-data`): a map flag setting set twice there is the union.
- Every profile name and profile key stays in `dynamic/<platform>.yaml`, even empty: `chezmoi
  init` fails for a profile without its data layer.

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
  setting group. The same dotted name in the flag spec, every data layer and `helpers/getSetting`,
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
- One helper call per file, the name written out (`"name" "general-alias"`), never a `range`
  over names (`tests/source/02-feature-flags.sh`).
- Every template helper takes `(dict "context" . ...)`.
- A template helper starts with a TSDoc-style doc comment (summary, then `@internal`, `@remarks`,
  `@param`, `@returns`, `@throws`, `@see`, `@example` in that order), a blank line, then code.
  Format: [AGENTS.md](AGENTS.md#templates), checked by `tests/source/13-helper-docs.sh`:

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
{{ $zsh := includeTemplate "cdata/featureFlags/helpers/getObj" $flag | fromJson }}  {{/* .enabled .value .settings .requires .spec */}}
{{ range includeTemplate "cdata/featureFlags/helpers/list" (dict "context" . "enabled" true "namespace" "tools") | fromJson }}{{ . }}{{ end }}
{{ $value := includeTemplate "cdata/featureFlags/helpers/getVal" $flag | fromJson }}
{{ $size := includeTemplate "cdata/featureFlags/helpers/getSetting" (dict "context" . "flag" "shell/zsh" "key" "history.size" "type" "integer") | fromJson }}
{{ with includeTemplate "cdata/featureFlags/helpers/getSpec" (dict "context" . "flag" "tools/neovim" "key" "value") }}{{ $data := fromJson . }}{{ end }}
{{ includeTemplate "cdata/featureFlags/helpers/getFile" (dict "context" . "flag" "shell/zsh" "name" "general-history") }}
{{ includeTemplate "cdata/featureFlags/helpers/getVerifyFile" (dict "context" . "flag" "shell/zsh") }}

{{ includeTemplate "cdata/settings/helpers/getPlatform" (dict "context" .) }}
{{ includeTemplate "cdata/settings/helpers/getProfile" (dict "context" .) }}
{{ includeTemplate "cdata/settings/helpers/getVariant" (dict "context" .) }}
{{ $x := includeTemplate "cdata/settings/helpers/getVal" (dict "context" . "key" "a.b" "default" 1) | fromJson }}

{{ $dir := includeTemplate "cdata/directories/helpers/getPath" (dict "context" . "flag" "kamontat/directory") | fromJson }}
{{ range includeTemplate "cdata/directories/helpers/list" (dict "context" .) | fromJson }}{{ .flag }} {{ .path }}{{ end }}
{{ includeTemplate "cdata/directories/helpers/render" (dict "context" .) }}

{{ $method := includeTemplate "cdata/dependencies/helpers/getMethod" (dict "context" . "flag" "tools/neovim") | fromJson }}
{{ range includeTemplate "cdata/dependencies/helpers/list" (dict "context" . "installer" "apk") | fromJson }}{{ .flag }} {{ .name }}{{ end }}
{{ includeTemplate "cdata/dependencies/helpers/renderApk" (dict "context" .) }}
```

### Feature flag template helpers

- `getObj`: the resolved feature flag (`.enabled .value .settings .requires .spec`). `.settings`
  is flat, keyed by setting name: `index $flag.settings "history.size"`, not
  `.settings.history.size` (or use `getSetting`).
- `isEnabled`, `isDisabled`, `getVal`: whether it is an enabled flag, a disabled flag, its flag
  value.
- `getSetting`: one flag setting by setting name (`history.size`); with `type` (`boolean`,
  `integer`, `string`, `list`, `map`, or `bool`, `int`, `str`) it fails on another type.
- `getSpec`: the data of the current choice (map `choices`). Empty for list `choices` or a disabled
  flag; fails without `choices`.
- `getFile`: one file of flag content, `home/.featureFlags/<namespace>/<name>/<file>`:
  - `<file>.tmpl` is rendered; `<file>.txt` or `<file>` is included as is.
  - Rendered whether the flag is enabled or not.
  - `"optional" true`: a missing file renders nothing.
  - Refuses a name with a leading `_` (reserved: `_verify`).
- `getEnabledFile`, `getDisabledFile`: `getFile`, but empty while the flag is disabled (enabled).
- `getVerifyFile`: the `kdf-verify.sh` block of one feature flag: a group line, then its flag verify
  file's checks, or a note (none, or disabled).
- `list`: the names of the defined feature flags, sorted; `"enabled"` keeps the enabled or the
  disabled ones, `"namespace"` the ones of one namespace (`"tools"`). Read a flag with `getObj`.
- `validate`: checks every feature flag entry of every data layer. Called once from
  `.chezmoiignore`: `apply`, `diff`, `status`, `managed` fail on a bad entry.

### Settings template helpers

- `getPlatform`, `getProfile`, `getVariant`: the init answers, as plain strings.
- `getVal`: `settings.<key>` through the data layers, with a default.

### Directories template helpers

- `getPath`: `{"path": "<project root>/<name>", "shortName": "..."}` of one project folder flag.
  - Project root segments and `name`: letters, digits, `.`, `_`, `-`; not `.` or `..`.
  - `shortName`: lowercase letters and digits.
  - Anything else fails (the zsh title and the script state file need safe names).
- `list`: `[{"flag", "path"}]` of enabled project folder flags, fixed order.
- `render`: the lines of `directories.txt` (`<project folder>  # flag: <flag>`, aligned).

### Dependencies template helpers

- `getMethod`: the install method of one install flag on this platform (`true` resolved, `""` for a
  disabled flag).
- `list`: `[{"flag", "name", "extrepo"}]` for one dependencies installer, fixed order.
- `getLocations`: known install paths of a command, as shell words.
- `render<Dependencies installer>` (`renderApk`, ...): the lines of its script state file
  (comments aligned).

## Chezmoi scripts and script state files

`chezmoi diff` shows a changed `run_onchange_` chezmoi script as a whole new file (behavior suite
test 13). So each chezmoi script writes its data to its own script state file under
`~/.local/share/kdf/`, which diffs line by line. The name is the script's without `run_`,
`once_`, `onchange_`, `before_`, `after_` and `.tmpl` (directories script: `directories.txt`).

- Script and script state file render from one template helper, so they cannot disagree.
- The script keeps only a `sha256sum` of that data (it reruns when the data changes) plus the
  commands, and logs each step through `scripts/helpers/log`.
- Every chezmoi script is `after_`: the script state files exist first.

## Installs

An install flag's flag value is its install method: `true` picks the platform's first
dependencies installer the flag supports, a string names one. Flag spec: `value.type: str`;
`value.choices` maps each install method to the package (a name, or a map with `name` and, for
`apt`, `extrepo`). `excludePlatforms` with `excludeReason` drops a method on some platforms: `true`
skips it there, naming it fails with the reason.

The render fails when:

- the install method is not in `spec.value.choices`;
- it is not a dependencies installer of the platform, or `true` finds none;
- the install method is `mise` and `tools/mise` is a disabled flag;
- the dependencies installer has no dependencies script yet (`zinit`).

Dependencies scripts run in name order: `-apk`, `-apt`, `-brew` < `-mise` < `-zinit`, so the
system dependencies installer runs first. A new dependencies installer must keep this
(`tests/source/11-installs.sh`). Each installs only what is missing:

- `apk`: `apk info -e`, then `apk add`.
- `apt`: `dpkg-query`, then `apt-get update`, `extrepo enable`, `apt-get install`.
- `brew`: `brew bundle install --no-upgrade` (Homebrew is installed before chezmoi).
- `mise`: `mise use --global <tool>@latest`, with the XDG folders `~/.zshrc` exports.

The `mise` dependencies script finds `mise` on `PATH`, then in the Homebrew prefixes and
`~/.local/bin`.

## Add a feature flag

1. Add its flag definition to `home/.chezmoidata/_definitions/featureFlags/<namespace>.yaml`:
   description and flag spec (type and default of the flag value and each flag setting, choices
   for named values). `_example.yaml` there shows every form.
2. Enable it in `_base.yaml` or `dynamic/<platform>.yaml`.
3. Put its flag content in `home/.featureFlags/<namespace>/<name>/`, files grouped by prefix
   (`general-alias.tmpl`). Add the managed target, reading the flag through template helpers.
4. While the flag is disabled, call `{{ abortEmpty }}` at the top of the target's template: no
   file, an existing one removed, no script run (`tests/chezmoi/14-abort-empty.sh`). Only when
   `abortEmpty` cannot (a folder, a target that must stay), add a line in the sandbox-marker
   branch of `home/.chezmoiignore`.
5. Add tests to the source suite (see `04-shell-zsh.sh`).
6. Add its line to `home/dot_local/bin/executable_kdf-verify.sh.tmpl`, in flag name order:

   ```text
   {{ includeTemplate "cdata/featureFlags/helpers/getVerifyFile" (dict "context" . "flag" "<flag>") }}
   ```

   Add its flag verify file (`_verify.tmpl`) and its cases in `tests/source/06-apply-verify.sh`:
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

- `{{/* */}}`: internal notes. Not installed.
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

Both suites use an isolated temp source directory, destination, config and state: safe on any
machine. The host has no sandbox marker, so the apply path is skipped; run it in a sandbox
container. Every behavior change comes with a test.

### Behavior suite

Pins the chezmoi behavior this repository relies on (merge order, `init` data, prompts, verify,
`abortEmpty`). Each test and what to do when it fails:
[`tests/chezmoi/README.md`](tests/chezmoi/README.md).

### Source suite

- `01-host-guard.sh`: without the sandbox marker nothing is managed; with it, everything.
- `02-feature-flags.sh`: feature flag template helpers, data layers, types, every validation
  failure, `_example.yaml`.
- `03-settings.sh`: settings template helpers.
- `04-shell-zsh.sh`: `~/.zshrc` per flag setting, `zsh -n`, title prefixes, mise activation.
- `05-data-resolves.sh`: every data layer valid; every feature flag resolves for every profile.
- `06-apply-verify.sh`: `kdf-verify.sh`, every check passing and failing.
- `07-vcs-git.sh`: `~/.gitconfig` keys and flag settings.
- `08-ci-linters.sh`: workflow triggers, jobs, MegaLinter setup, linter mise tasks, mise layout.
- `09-directories.sh`: project folder flags, their script state file, the directories script
  and its logs.
- `10-docker.sh`: Dockerfiles, shared section, sandbox marker only in `sandbox`, the `release`
  target, `docker-bake.hcl`.
- `11-installs.sh`: install flags, dependencies installers, install methods, script state files,
  dependencies scripts.
- `12-release.sh`: the release workflow (triggers, publish switch, registries, tags), the next
  calendar version on temp git repositories, the dependabot docker folder.
- `13-helper-docs.sh`: the doc comment of every template helper (summary, tags and their order,
  width).

### kdf-verify.sh

Rendered from `home/dot_local/bin/executable_kdf-verify.sh.tmpl`; report helpers (sections,
PASS / FAIL / SKIP, colors) in `home/dot_local/bin/dot_kdf-utils/report.sh`. Calls chezmoi only for
its version, so it works after `--purge-binary`. Checks the shape of each managed target, not the
bytes (CI's `chezmoi verify` does that). Refuses to run without the sandbox marker.

## CI

`.github/workflows/main.yaml`, on `ubuntu-latest`, for pull requests into and pushes to `main`.
Jobs:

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

`.github/workflows/release.yaml` builds each distro's dotfiles image and makes the release.

- Triggers: pull requests into `main` (build only), every Monday 01:00 UTC, and by hand
  (`workflow_dispatch`).
- Versions: calendar versioning, git tag `v<YYYY>.<M>.<N>`, `N` counting releases in the month
  from 0.

Jobs:

1. `prepare`: the next version (`.github/actions/resolve-version`) and the publish switch.
2. `image`: per distro, the bake workflow of
   [docker/github-builder](https://github.com/docker/github-builder) (target `release`, native
   amd64 and arm64 runners). Pushes to `ghcr.io/kc-workspace/dotfiles` and `kamontat/dotfiles`
   only with the publish switch on. Tags: README, [Dotfiles image](README.md#dotfiles-image).
3. `release`: only with the publish switch on. Release note (git-cliff), git tag, GitHub release
   (`gh release create`), then `CHANGELOG.md` prepended and pushed to `main`.

The publish switch is `enabled=false` in the step "Decide publish" of `prepare`. With
`enabled=true`, a non-pull-request run on `main` pushes and releases. Turn it on only with the host
guard removal and the uncommented apply of the `release` target.

Secrets needed once the publish switch is on:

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

Fix what a linter reports. Turn a rule off repository-wide in its config, reason above it; an
inline directive covers one line or file, reason next to it. MegaLinter settings live only in
`.mega-linter.yml`, never as `env:` or `with:` in the workflow.

### Pins

`.mise/config.toml` pins the linter versions of CI's MegaLinter image. Two checks keep them in
step: `tests/source/08-ci-linters.sh` (the config names the action's tag) and `linters:pins`, the
first step of `lint` (commit, image, versions). When Dependabot moves the action, update the tag
and versions in `.mise/config.toml`; the image prints them:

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
