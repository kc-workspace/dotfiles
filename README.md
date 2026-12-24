# kc's dotfiles

Personal dotfiles for [kamontat](https://github.com/kamontat), managed with
[chezmoi](https://www.chezmoi.io). This is v2: the data model from
[`docs/REDESIGN.md`](docs/REDESIGN.md), built up from an empty source one feature flag at a time.
`chezmoi init` writes chezmoi's own config (`~/.config/chezmoi/chezmoi.yaml`); `chezmoi apply`
writes what the enabled flags manage:

| Flag | Manages | Settings |
|---|---|---|
| `shell/zsh` | `~/.zshrc`: core zsh only (env, PATH, history, aliases, key bindings, completion, title), and `mise activate zsh` while `tools/mise` is enabled | `keymap`, `history.shared`, `history.size`, `paths`, `title.mode`, `title.pathPrefixes` |
| `vcs/git` | `~/.gitconfig`: plain git settings (core, init, log, blame, colors, aliases, push, pull, column, rerere, branch); no identity, signing, credentials, git-lfs or `includeIf` | `editor`, `defaultBranch` |
| `config/directories` | nothing alone (on by default): the root folder of the `<group>/directory` flags | `root` (relative to `$HOME`, `Projects`) |
| `kamontat/directory` | `~/<root>/<name>` (`~/Projects/Personal`; every layer except docker `none`), created on apply, never removed, listed in `~/.local/share/kdf/directories.txt`; zsh title prefix `[PS]` | `name`, `shortName` |
| `smartertravel/directory` | `~/<root>/<name>` (`~/Projects/Smartertravel`; the mac, and lite or higher elsewhere: not linux `machine/minimal`, docker `minimal` or `none`), created on apply, never removed, listed in `~/.local/share/kdf/directories.txt`; zsh title prefix `[ST]` | `name`, `shortName` |
| `tools/mise` | the `mise` command, installed with brew (darwin), apt (debian, ubuntu: from the mise apt repository, enabled with `extrepo`) or apk (alpine); every variant but docker `none`; activated in interactive zsh by `shell/zsh`, so the tools it installs are on `PATH` | value: install method (`true`, `brew`, `apt`, `apk`) |
| `tools/neovim` | the `nvim` command, installed with brew, apt, apk or mise (not mise on alpine: no musl build); every variant but docker `none` | value: install method (`true`, `brew`, `apt`, `apk`, `mise`) |

A folder deleted by hand is not created again by a plain `chezmoi apply`: the script is
`run_onchange_`, so it runs only when its text (the folder list) changes. `kdf-verify.sh` reports
it as a failed `~/<folder> is a directory` check. To run the script again:

```shell
chezmoi state delete --bucket=entryState --key="$HOME/.chezmoiscripts/directories.sh" && chezmoi apply
```

(`chezmoi state delete-bucket --bucket=entryState` does the same for every `run_onchange_` script.)

`_definitions` holds only flags that manage something; a flag is defined in the epic that builds it.
Without a flag, `apply` always writes `~/.local/bin/kdf-verify.sh`, the check of an applied home
(see [Tests](#tests)).

```text
.chezmoiroot                        # home
.chezmoiversion                     # pinned chezmoi version
.github/workflows/main.yaml         # CI: jobs lite (pull request), full (push), lint; see Tests
.mega-linter.yml                    # CI job lint: MegaLinter, only the four linters below
.github/linters/                    # linter configs (MegaLinter's default place)
  .yamllint.yml                     # yamllint config (YAML rules of AGENTS.md)
  .markdownlint.yaml                # markdownlint config
.markdownlintignore                 # files markdownlint leaves out (markdownlint-cli reads it at the root)
.mise/config.toml                   # mise: tools and linter versions (no root mise.toml)
.mise/tasks/                        # mise file tasks (*.sh): sandbox:start / sandbox:stop, linters, linters:<name>
  linters/pins.sh                   # job lint: action commit = tag, image and versions = .mise/config.toml
.mise/lib/                          # code the tasks share: linters.sh (files and runs, as MegaLinter), sandbox.sh
docker/                             # sandbox images: debian.Dockerfile (ubuntu, debian), alpine.Dockerfile
docs/
  REDESIGN.md                       # the design
  SANDBOX.md                        # the docker sandbox: with the CI runner the only place this source applies
  data-v1.yaml                      # v1 data dump, for comparison
tests/
  chezmoi/                          # chezmoi behavior the design relies on
  source/                           # checks on the real source (host guard, helpers, flags, kdf-verify.sh)
home/
  .chezmoi.yaml.tmpl                # host guard, profile.name / profile.variant / platform
  .chezmoiignore                    # host guard, targets of disabled flags
  dot_zshrc.tmpl                    # ~/.zshrc (shell/zsh), assembled from flag content
  dot_gitconfig.tmpl                # ~/.gitconfig: one block per enabled flag (vcs/git)
  dot_local/bin/executable_kdf-verify.sh.tmpl  # ~/.local/bin/kdf-verify.sh (no flag): checks the applied home
  dot_local/bin/dot_kdf-utils/      # ~/.local/bin/.kdf-utils/*.sh: shared helpers of the kdf-* commands (sourced)
  dot_local/share/kdf/              # ~/.local/share/kdf/: one state file per script (what it is rendered from)
    directories.txt.tmpl            # the folders of the enabled <group>/directory flags (record, real diff)
    dependencies-<installer>.<ext>.tmpl  # what the tools/* flags install with that installer (brew .Brewfile, apt / apk .txt, mise .toml)
  .chezmoiscripts/                  # run_* scripts, no target of their own: a hash of their state file + commands
    run_onchange_after_directories.sh.tmpl  # mkdir -p of each folder in directories.txt (never removes)
    run_onchange_after_dependencies-<installer>.sh.tmpl  # installs what its state file lists (never upgrades or removes)
  .featureFlags/<namespace>/<name>/  # content files of a flag; the flag name is the directory
  .chezmoidata/
    _definitions/profiles.yaml      # names, variants, default variant
    _definitions/platforms.yaml     # installers per platform, in the order value true tries them
    _definitions/featureFlags/*.yaml  # one file per namespace (shell, vcs, config, kamontat, smartertravel, tools); only flags in use
    _base.yaml                      # _base
    dynamic/<platform>.yaml         # _dynamic.<platform>.<name> and <name>/<variant>
  .chezmoitemplates/
    cdata/featureFlags/helpers/     # get, list, isEnabled, value, setting, content, validateAll
    cdata/settings/helpers/         # platform, profileName, variant, get
    cdata/directories/helpers/      # path (one flag), list (enabled flags, fixed order), render (state file lines)
    cdata/dependencies/helpers/     # method (one flag), list (one installer), installers, locations, brew / apt / apk / mise (state file lines)
    cdata/*/internal/               # read the raw data layers (with validateAll, the only ones)
    zshrc/helpers/                  # h1, h2, h3 headings of ~/.zshrc
```

Edit the data in `home/.chezmoidata`; [`docs/data-v1.yaml`](docs/data-v1.yaml) is the previous
data, kept as the reference for flags still to build.

## Try it

> **This source is sandbox-only for now.** It does nothing on a real machine (see [Host guard](#host-guard)).
> Besides the sandbox it applies only on the throwaway runner of a CI job (see [CI](#ci)).

```shell
mise run sandbox:start alpine --apply   # init + apply, then a shell in the container
mise run sandbox:stop                   # throw it away
```

Three ways to start (init + apply, init only, raw) are in [`docs/SANDBOX.md`](docs/SANDBOX.md).

## Host guard

A root-owned marker file, `/etc/kdf-sandbox`, says "this system may be changed". Two things create
it, both on a system that is thrown away: the sandbox image (target `sandbox` of
`docker/*.Dockerfile`) and one step of the CI jobs (`.github/workflows/main.yaml`, on the GitHub
runner). Nothing a real machine runs creates it: no template, script or task of this source.
Without it:

1. `home/.chezmoi.yaml.tmpl` fails first, so `chezmoi init` cannot write a config.
2. `home/.chezmoiignore` ignores every target (`**`), so on a machine that already has a
   `chezmoi.yaml` the commands `apply`, `update`, `diff`, `status` and `managed` see nothing:
   no files, directories, removals, scripts or externals.

Without the marker `.chezmoiignore` must render `**` and nothing else (a `!pattern` line would beat
it); other patterns go in its marker-present branch. Helper calls go there too, so a machine with
an older `chezmoi.yaml` (no saved profile) never evaluates them.

Not covered:

- `chezmoi update` still pulls the source repository.
- Templates of `.chezmoiexternal.*` / `.chezmoiremove` are still executed (their entries are
  ignored), so such a template must check the marker itself before calling anything with side effects.
- With an existing config, `status` / `diff` print "config file template has changed, run chezmoi
  init"; that `init` fails on the guard and leaves the existing config untouched.

## What the config template does

1. Fails without the sandbox marker (see [Host guard](#host-guard)).
2. Reads `.chezmoidata` itself (it is not in `.` during `init`, see
   [`tests/chezmoi`](tests/chezmoi/README.md) 04).
3. `platform` first, then `profile`, then `variant` (see below).
4. `profile.name`: detected (`GITHUB_ACTIONS=true` gives actions, `DOCKER=true` gives docker,
   otherwise machine).
5. `profile.variant`: default from `_definitions.profiles.<name>.defaultVariant`.
6. `platform`: detected (`darwin`, `linux/<os-release id>`).
7. Fails if `_dynamic.<platform>.<name>/<variant>` does not exist (through the `cdata` layer
   helper: `.chezmoitemplates` is available during `init`,
   [`tests/chezmoi`](tests/chezmoi/README.md) 04).
8. Saves the answers in `chezmoi.yaml` under `data._overrides.settings`.

These are the only prompts, asked in that order (`platform`, `profile`, `variant`) and saved once.
Without a TTY, `--promptDefaults` takes the detected / default values and
`--promptString "variant=minimal"` (or `"platform=...,profile=...,variant=..."`) sets them. Change a
saved answer with `--prompt` plus `--promptString` (see [`tests/chezmoi`](tests/chezmoi/README.md)
06, 07). Invalid values fail with the allowed list.

## Feature flags

A flag is defined once in `_definitions.featureFlags` and set by any layer:

```yaml
## home/.chezmoidata/_definitions/featureFlags/<namespace>.yaml
_definitions:
  featureFlags:
    shell/zsh:
      description: Core zsh config (~/.zshrc)
      requires: []              ## flags that must be enabled when this one is
      spec:                     ## optional, only here: the values a layer may choose
        settings:
          keymap:               ## a map: each allowed value with its data (the bindkey option)
            auto: {}
            emacs:
              bindkey: -e
            vi:
              bindkey: -v
          title:
            mode: [none, path]  ## a list: the allowed values, nothing attached
      default:
        value: false            ## boolean | integer | string
        settings:               ## <key>: boolean | integer | string | list of them | map
          keymap: auto
          history:              ## a map of settings, at most 2 levels below settings
            size: 1000
          paths: []

## home/.chezmoidata/_base.yaml, dynamic/<platform>.yaml, or _overrides in chezmoi.yaml
_base:
  featureFlags:
    shell/zsh:
      value: true
      settings:
        history:
          size: 5000            ## history.shared keeps its default: maps merge per key
```

Data files use block YAML. Flow (JSON) syntax only for a short list (`[a, b]`: one line, at
most 100 columns) and for the empty map `{}`; never for a map with content (checked by
`tests/source/05-data-resolves.sh`).

- Layers, later wins: `default` < `_base` < `_dynamic.<platform>.<name>` <
  `_dynamic.<platform>.<name>/<variant>` < `_overrides`. Maps merge per key (nested maps too); a
  scalar or a list is replaced by the later layer.
- A setting is a boolean, an integer, a string, a list of them, or a map of settings. Maps nest at
  most 2 levels below `settings`; a list holds scalars only. A key that is a map in the definition
  is a map in every layer, and a scalar or list key never becomes a map. Keys have no dot.
- Disabled when `value` is `false`, `0` or `""`; enabled otherwise. The strings `"false"` and `"0"`
  are **enabled**.
- An integer stays an integer (`2`, also when written `2.0`); other numbers (`2.5`) are rejected.
- A scalar setting without a spec keeps the type of its default: no string (or list) where the
  default is an integer.
- `spec` (only in `_definitions`; a layer that sets it fails) lists the values a layer may choose,
  for `value` and for each scalar setting. `spec.settings` mirrors `default.settings` (nested
  maps, no dotted keys); a spec key that is not a setting, or that is a list setting, fails. A leaf
  is a **list** of the allowed scalars, or a **map** from allowed value to fixed data: a scalar or
  a map of scalars and lists of scalars (`{}` for no data, no deeper map). A list compares type
  and value (`3` is not `"3"`); a map key is a string, so a map leaf in `spec.settings` needs a
  string setting (use a list otherwise). An empty leaf (`[]` or `{}`) fails. The off values
  `false`, `0` and `""` are always allowed for `value` and never listed, not even as a map key
  (YAML `false:` and `0:`). The default must be in the spec too.

  ```yaml
  spec:
    value:                      ## a map: each choice carries fixed data
      brew: awscli
      apk:
        name: aws-cli
        deps: [py3]
      mise: {}
  ```

- The render fails with the flag and the layer when: the flag is not defined, `value` is not a
  scalar, a list holds a non-scalar, a map is nested too deep or sits where the definition has none
  (or the other way round), a setting key (at any level) is not in `default.settings`, a scalar
  setting changes type, a value or a setting is outside its spec (the error lists the allowed
  values), the spec itself is malformed, or an enabled flag `requires` a disabled one.

One run with another value:
`chezmoi apply --override-data '{"_overrides":{"featureFlags":{"shell/zsh":{"settings":{"keymap":"vi"}}}}}'`.

### Installs (`tools/*`)

A `tools/*` flag (later also `apps/*`, `packages/*`) installs one thing, and its value says how:
the **install method**. `true` picks the first installer of the platform that the flag supports,
a string names one; `false` or `""` is off. The supported methods are the flag's `spec.value`, a
map from method to the package name for it (a string, or a map with `name`; for apt also
`extrepo`, an [extrepo](https://salsa.debian.org/extrepo-team/extrepo) repository to enable
first):

```yaml
## home/.chezmoidata/_definitions/platforms.yaml: the installers of each platform, in the order true tries them
_definitions:
  platforms:
    darwin:
      installers: [brew, mise, zinit]
    linux/alpine:
      installers: [apk, mise, zinit]   ## linux/debian, linux/ubuntu: [apt, mise, zinit]

## home/.chezmoidata/_definitions/featureFlags/tools.yaml
    tools/neovim:
      spec:
        value:
          brew: neovim
          apt: neovim
          apk: neovim
          mise: neovim
      default:
        value: false

## _base.yaml: brew on darwin, apt on debian / ubuntu, apk on alpine; a layer may name one (value: mise)
    tools/neovim:
      value: true
```

- The render fails when the method is not in `spec.value` (every layer, `validateAll`), when it
  is not an installer of the platform or `true` finds none (`cdata/dependencies/helpers/method`,
  called from `.chezmoiignore`, so `apply`, `diff`, `status` and `managed` fail too), and when the
  method is `mise` while `tools/mise` is disabled (checked like `requires`).
- `true` is allowed only for these namespaces; any other flag with a `spec.value` fails on it.
  A `tools/*` flag without a map `spec.value` fails.
- One script and one state file per installer (`directories` pattern, see
  [Visible script state](docs/REDESIGN.md#visible-script-state)): the state file
  `~/.local/share/kdf/dependencies-<installer>.<ext>` lists the packages, one line per flag with
  the flag noted (`neovim  # flag: tools/neovim`, `brew "neovim" # flag: tools/neovim`, in
  mise's TOML a `## flag: tools/neovim` line above the tool); the script
  `run_onchange_after_dependencies-<installer>.sh` keeps the `sha256sum` of those lines and the
  commands. An installer no enabled flag uses has neither (`.chezmoiignore` ignores both).
- Turning an installer off (its last flag disabled or moved to another method) uninstalls
  nothing: chezmoi stops managing the state file and leaves it on disk as the last record of what
  that installer was given, and the packages stay installed (mise also keeps the tool in
  `~/.config/mise/config.toml`). To clean up by hand: delete the state file
  (`rm ~/.local/share/kdf/dependencies-mise.toml`), then remove what it lists with that
  installer: `mise unuse -g <tool>` (drops it from the global config; `mise uninstall` for the
  install itself), `sudo apt-get remove <package>`, `sudo apk del <package>` or
  `brew uninstall <formula>`.
- A method can be excluded on a platform where it does not work: the data of that method in
  `spec.value` is a map with `excludePlatforms` (platform names) and `excludeReason` (see
  [Add a flag](#add-a-flag)). `true` skips it there,
  naming it fails with the reason (`tools/neovim` with `mise` on alpine: mise installs the glibc
  build of neovim, and there is no musl build).
- A method that is an installer of the platform without an install script yet (`zinit`) fails the
  render instead of installing nothing.
- The scripts install only what is missing and never upgrade or remove: apk (`apk info -e`, then
  `apk add`), apt (`dpkg-query`, then `apt-get update`, `extrepo enable` for a repository a
  package needs, `apt-get install`), brew (`brew bundle install --no-upgrade` on the Brewfile;
  Homebrew itself is installed before chezmoi runs), mise (`mise use --global <tool>@latest`,
  which writes `~/.config/mise/config.toml`). They run as `sudo` unless already root.
- The mise script runs `mise use --global` with the XDG directories `~/.zshrc` exports
  (`~/.config`, `~/.local/share`, `~/.cache`), not the caller's, so the shell's mise reads the
  config and the installs it wrote even when `chezmoi apply` runs with other `XDG_*` values;
  the mise checks of kdf-verify.sh use the same.
- The mise script, the mise checks of kdf-verify.sh and `~/.zshrc` look for an executable
  `mise` on `PATH`, then in the Homebrew prefixes and `~/.local/bin`
  (`cdata/dependencies/helpers/locations`), as on a fresh Mac where brew just installed it and the
  shell does not have it on `PATH` yet.
- With `shell/zsh` and `tools/mise` enabled, `~/.zshrc` runs `eval "$(mise activate zsh)"`
  (`home/.featureFlags/shell/zsh/tools-mise.tmpl`, its own `if` block in `home/dot_zshrc.tmpl`,
  after PATH and before compinit), so a tool installed with mise (`tools/neovim: mise`) is on
  `PATH` in every interactive zsh. While mise is not installed yet, the block does nothing.
  Activation, not shims: `~/.zshrc` runs only in interactive shells; shims would need
  `~/.zprofile` or `~/.zshenv`, which no flag manages. Scripts use `mise exec -- <tool>`.
- Order: chezmoi runs scripts in the order of their names, and all of them are `after_` (the state
  files exist first). `dependencies-apk`, `-apt` and `-brew` sort before `dependencies-mise`, which
  sorts before a later `dependencies-zinit`, so the system installer always runs first and mise
  exists when its script runs. A new installer must keep this (`tests/source/11-installs.sh`
  checks that each platform's installers are in sort order, system installer first).
- `tools/mise` on debian / ubuntu: mise is not in the Debian or Ubuntu archive; its documented apt
  install (<https://mise.jdx.dev/installing-mise.html>, Debian 11+, Ubuntu 22.04+) enables the
  mise repository with `extrepo`, which stays with the system package manager (updates with the
  system, nothing in `~/.local/bin`).

### Helpers

Templates and `.chezmoiignore` read flags and settings only through these (usage is at the top of
each file in `home/.chezmoitemplates/cdata/`). Every helper takes `(dict "context" . ...)`. The
flag helpers and `settings/helpers/get` return JSON: pipe to `fromJson`.

```text
{{ $flag := dict "context" . "flag" "shell/zsh" }}
{{ if includeTemplate "cdata/featureFlags/helpers/isEnabled" $flag | fromJson }}...{{ end }}
{{ $zsh := includeTemplate "cdata/featureFlags/helpers/get" $flag | fromJson }}  {{/* .enabled .value .settings .requires .spec */}}
{{ range includeTemplate "cdata/featureFlags/helpers/list" (dict "context" . "enabled" true) | fromJson }}{{ .name }}: {{ .description }}{{ end }}
{{ $value := includeTemplate "cdata/featureFlags/helpers/value" $flag | fromJson }}
{{ $size := includeTemplate "cdata/featureFlags/helpers/setting" (dict "context" . "flag" "shell/zsh" "key" "history.size" "type" "integer") | fromJson }}
{{ with includeTemplate "cdata/featureFlags/helpers/spec" (dict "context" . "flag" "tools/aws" "key" "value") }}{{ $data := fromJson . }}{{ end }}

{{ includeTemplate "cdata/featureFlags/helpers/content" (dict "context" . "flag" "shell/zsh" "name" "general-history") }}  {{/* plain text */}}

{{ includeTemplate "cdata/settings/helpers/platform" (dict "context" .) }}     {{/* plain string */}}
{{ includeTemplate "cdata/settings/helpers/profileName" (dict "context" .) }}  {{/* plain string */}}
{{ includeTemplate "cdata/settings/helpers/variant" (dict "context" .) }}      {{/* plain string */}}
{{ $x := includeTemplate "cdata/settings/helpers/get" (dict "context" . "key" "a.b" "default" 1) | fromJson }}

{{ $dir := includeTemplate "cdata/directories/helpers/path" (dict "context" . "flag" "kamontat/directory") | fromJson }}  {{/* .path .shortName */}}
{{ range includeTemplate "cdata/directories/helpers/list" (dict "context" .) | fromJson }}{{ .flag }} {{ .path }}{{ end }}
{{ includeTemplate "cdata/directories/helpers/render" (dict "context" .) }}  {{/* plain text */}}

{{ $method := includeTemplate "cdata/dependencies/helpers/method" (dict "context" . "flag" "tools/neovim") | fromJson }}  {{/* "apk", "" when off */}}
{{ range includeTemplate "cdata/dependencies/helpers/list" (dict "context" . "installer" "apk") | fromJson }}{{ .flag }} {{ .name }} {{ .extrepo }}{{ end }}
{{ range includeTemplate "cdata/dependencies/helpers/installers" (dict "context" . "used" true) | fromJson }}{{ . }}{{ end }}
{{ includeTemplate "cdata/dependencies/helpers/apk" (dict "context" .) }}  {{/* plain text; also apt, brew, mise */}}
```

`dependencies/helpers/method` returns the install method of one `tools/*`, `apps/*` or
`packages/*` flag on the current platform (`true` resolved, `""` while off) and fails as listed in
[Installs](#installs-tools). `dependencies/helpers/list` returns `[{"flag", "name", "extrepo"}, ...]`
for one installer: the enabled install flags whose method it is, in a fixed order (one explicit
block per flag), with the package from `spec.value` (a name of letters, digits and `+ . _ @ / -`;
anything else fails). `dependencies/helpers/locations` (`"command" "mise"`) renders the known
install locations of a command as shell words for a `for` loop (plain text).
`dependencies/helpers/installers` returns the platform's installers in order (`"used" true`:
only those `list` is not empty for). `dependencies/helpers/<installer>` renders
the data lines of that installer's state file; the state file and the script both use it.

`featureFlags/helpers/spec` takes `"key" "value"` or `"key" "settings.<setting>"`
(`settings.title.mode`) and returns the fixed data of the current choice from a map spec (a
scalar, a map, or `{}`); it renders nothing for a list spec and for an off value, and fails when
the key has no spec.

`directories/helpers/path` takes one `<group>/directory` flag and returns
`{"path": "<root>/<name>", "shortName": "<shortName>"}`: `root` from `config/directories`, the
path relative to `$HOME` (`Projects/Personal`). Both `root` and `name` take an allowlist: a
`name`, and each `/`-separated segment of `root`, is letters, digits, `.`, `_` and `-` only and not
`.` or `..`; `root` has no empty segment (no leading, trailing or double `/`). Anything else (a
space, `~`, `$`, `:`, glob or regex characters, quotes) fails the render: the zsh title splits its
entry at `:` and matches the folder with `=~`, and the state file has one folder per line. A
`shortName` must be lowercase letters and digits. It does not check
that the flag is enabled. The zsh title writes the folder in shell single quotes after `"$HOME"`,
so nothing in it is expanded.

`directories/helpers/list` returns `[{"flag", "path"}, ...]` for the enabled group flags, in a
fixed order (one explicit block per flag). `directories/helpers/render` turns it into the lines of
`~/.local/share/kdf/directories.txt` (`<folder>  # flag: <flag>`). The state file and the script
both use them, so they cannot disagree: the script keeps the `sha256sum` of `render` and one
`mkdir -p` per entry of `list` (rendered, not read back from the file, so quoting stays exact).
While no group flag is enabled the state file has its `##` header only (still managed, so the diff
shows the last folder removed) and the script renders empty.

`setting` takes a dotted key for a nested setting and keeps the type (a list stays a list); with
`type` (`boolean`, `integer`, `string`, `list`, `map`) it fails on any other type. An integer comes
back as `int64`: sprig functions that need `int` (`until`, `repeat`) take `(int $n)`.

`content` returns a file of the flag from `home/.featureFlags/<flag>/<name>` (flat directory, no
sub-directories; group files with a name prefix such as `general-` and `cleanup-`; `<name>.tmpl` is
rendered with the root data, `<name>.txt` or `<name>` is included as is) and nothing while the
flag is disabled; with `"optional" true` a missing file renders nothing instead of failing. `list`
returns every defined flag as `get` resolves it, sorted by name (`"enabled"` true or false keeps
only that state). A flag name is `<namespace>/<name>` (lowercase letters, digits, `-`): the same
string is its directory, on every platform. The namespace is a topic for a generic flag
(`shell/zsh`, `vcs/git`) and the group's name for a flag specific to a person or an organization
(`kamontat/git`, `kamontat/ssh`, `smartertravel/aws`).

Only the `internal/` templates read `_definitions` / `_base` / `_dynamic` / `_overrides`; managed
templates go through `helpers/`. `cdata/featureFlags/helpers/validateAll` checks every flag entry
of every layer (active or not: name defined, value / settings rules); `.chezmoiignore` calls it
once, so `apply`, `diff`, `status` and `managed` all fail on a misspelled flag name
(`execute-template` alone does not read `.chezmoiignore`). `settings/helpers/get` resolves
`settings.<key>` through the same layers.

Comments follow their purpose: `{{/* */}}` for internal notes about the source (rendering,
helpers, the host guard; not installed), `##` for documentation (installed with the file), `#`
only for commented-out code and tool directives. A file starts with its `##` header block, with a
blank line before (after the shebang) and after it; a YAML comment sits on the lines above its
field, at the field's indent (see [AGENTS.md](AGENTS.md#conventions)).

### Add a flag

1. Define it in `home/.chezmoidata/_definitions/featureFlags/<namespace>.yaml` (`default.value`,
   every setting key with its default; a `spec` for a value or a setting that is a choice of
   named values, such as `title.mode: [none, path]`). Define a flag only when something reads
   it. Namespace: a
   topic for a generic flag (`vcs/git`), the group's name for a person's or an organization's
   flag (`kamontat/git`, `smartertravel/aws`).
2. Enable it in `_base.yaml` or a `dynamic/<platform>.yaml` layer.
3. Put what the flag writes in `home/.featureFlags/<namespace>/<name>/`, add the target under
   `home/` and read the flag through the helpers (`content` for the files).
4. Add a line to the marker-present branch of `home/.chezmoiignore` that ignores the target while
   the flag is disabled (see `.zshrc`). Disabling a flag later leaves an applied file in place.
5. Add a test under `tests/source/` (see `04-shell-zsh.sh`).
6. Add the checks of the target to `home/.featureFlags/<namespace>/<name>/verify.tmpl` (bash,
   using `kdf_check` / `kdf_skip`; kdf-verify.sh includes it while the flag is enabled), and their
   cases to `tests/source/06-apply-verify.sh`. The file runs in the script's global scope: never
   `exit`, `return` or `set -e` (a failed check is `kdf_check`, the summary decides the status),
   and prefix its own variables and functions with the flag name (`zsh_rc`, `zsh_run`) so they
   do not collide with the script's or another flag's.

A new `tools/*` flag defines `spec.value` (each method it supports and its package for it), is
enabled with `value: true` (or a method) in a layer, adds its own `if` block to
`home/.chezmoitemplates/cdata/dependencies/helpers/list` (state files and scripts follow), and
has a verify file that checks the command is there (see `tools/neovim`: on `PATH`, or through
`mise which` for the mise method) and that the state file lists it. A new installer adds its
helper `cdata/dependencies/helpers/<installer>`, its state file and script, its `.chezmoiignore`
lines, and keeps the script order.

When a method does not work on a platform, its data in `spec.value` is a map with `name`,
`excludePlatforms` (platform names, keys of `_definitions.platforms`: `linux/alpine`, not
`alpine`; an empty list fails) and `excludeReason` (why, a non-empty string); each needs the
other. `validateAll`
checks them for every install flag, enabled or not. On such a platform `true` skips the method and
naming it fails with the reason:

```yaml
mise:
  name: neovim
  excludePlatforms: [linux/alpine]
  excludeReason: mise installs the glibc build of neovim, and there is no musl build for alpine
```

A new `<group>/directory` flag (`requires: [config/directories]`, settings `name` and
`shortName`) adds its own `if` block to `home/.chezmoitemplates/cdata/directories/helpers/list`
(the state file and the script follow) and to the zsh title
(`home/.featureFlags/shell/zsh/general-title.tmpl`), and its own verify file; nothing loops over
the flag list to find the group flags.

## Tests

Both run chezmoi against an isolated temp source, destination, config and state, so they are safe
on any machine.

```shell
bash tests/chezmoi/run-all.sh   # chezmoi behavior the design relies on
bash tests/source/run-all.sh    # the real home/: host guard, helpers, flags, data
```

| `tests/source/` | Checks |
|---|---|
| `01-host-guard.sh` | without the marker nothing is managed or applied (in the sandbox: the opposite) |
| `02-feature-flags.sh` | flag helpers: layers, types, enabled rule, every validation failure, `content` (also `optional`), `list` |
| `03-settings.sh` | settings helpers: platform, profile name, variant, generic getter |
| `04-shell-zsh.sh` | `~/.zshrc` per setting, `zsh -n`, `zsh -ic exit`; the title prefixes of the `<group>/directory` folders per layer combination, before `title.pathPrefixes`, read back by zsh (only `$HOME` expanded, the folder in single quotes); `tools/mise`: the `mise activate zsh` section (after PATH, before Cleanup, none when the flag is off), the lookup of the install script on every platform, and in zsh with a fake mise (on `PATH`, a non-executable one on `PATH` skipped silently, only in `~/.local/bin`, off `PATH` in a known location, not installed, flag off); the apply path only in the sandbox |
| `05-data-resolves.sh` | every flag entry of every layer is valid (`validateAll`, with negative cases); every defined flag resolves for every `_dynamic` layer combination |
| `06-apply-verify.sh` | `~/.local/bin/kdf-verify.sh`: not managed and refusing to run without the marker; in the sandbox, managed and executable, equal to a fresh render, refuses arguments, checks each `KDF_VERIFY_EXPECT_*` (alone, all three, mismatch, empty), the information, flags and summary parts, no colors without a terminal, the helper files (managed, missing), passes on the home a real apply leaves, fails on the right check for each other saved answer and each broken config or `~/.zshrc` or `~/.gitconfig`, and skips each while its flag is disabled; the `<group>/directory` folder checks (passes, folder removed or a file, flag disabled, `smartertravel/directory` enabled, another root; the state file missing, without the line, with another folder); the `tools/mise` and `tools/neovim` checks (pass, the state file missing or without the line, `nvim` or `mise` not on `PATH`, both flags disabled, the mise method of `tools/neovim` with and without `shell/zsh`; the mise activation check of `shell/zsh`: present only with `tools/mise`, fails when the activation line is removed) |
| `07-vcs-git.sh` | `~/.gitconfig`: every key git reads (exactly the managed sections, none of the left-out ones), off by default, both settings, rejected settings (`editor` with a control character, `defaultBranch` against the `git check-ref-format --branch` rules); the apply path only in the sandbox (not written and an existing file left alone while disabled) |
| `08-ci-linters.sh` | CI and linters: pull request bases `main` / `feat/v2-redesign`, push branches, jobs `lite`, `full`, `lint`, no `--purge-binary`, `chezmoi verify --exclude scripts` between the apply and kdf-verify.sh in both jobs, the `KDF_VERIFY_EXPECT_*` values per job, no `continue-on-error`, MegaLinter pinned with exactly the four linters, exactly the settings of `.mega-linter.yml` and none from the workflow (`env` or `with:` in any spelling of the key, `$GITHUB_ENV` in the lint job), no way to turn errors off, the pin check before it, `.mise/config.toml` pins of the same release and tasks that run all four or one, the linter configs in `.github/linters/` (default `LINTER_RULES_PATH`, none at the root), the `.yamllint.yml` rules (and on sample files when yamllint is on `PATH`), the linters tasks with stub linters (files picked, the task files included, one failure fails the run, the others still run), the task `linters:pins` with stub git, curl and docker, the mise layout (no root `mise.toml`, exactly the task files in `.mise/tasks/`, all `*.sh`, executable, with a description, the libraries in `.mise/lib/` sourced by their tasks, no `scripts/` or `sandbox/`, `mise tasks` lists all of them when mise is on `PATH`) |
| `09-directories.sh` | `config/directories`, `kamontat/directory`, `smartertravel/directory`: enabled per layer combination, `cdata/directories/helpers/path` (the `root` and `name` allowlist: a rejected case for each character group, empty, `.` and `..` segments; `shortName`), `requires`, the state file `~/.local/share/kdf/directories.txt` per layer combination (header only for docker `none`, fixed order, overrides), the script (one `mkdir -p` per state line, empty when none, its hash changes exactly when the list does, run with bash on a temp HOME: creates, never removes); the apply path only in the sandbox (folders created and equal to the state file, `diff` shows a removed state line, an empty script runs nothing, disabling a flag leaves its folder and files, the recovery command for a folder deleted by hand) |
| `10-docker.sh` | `docker/`: exactly the two Dockerfiles with their ignore files, stages `base` and `sandbox`, the shared section the same in both, the marker only in `sandbox`, chezmoi from `.chezmoiversion`, no profile env in the image; the Dockerfile and container name `sandbox:start` picks per distro and profile |
| `11-installs.sh` | `tools/mise`, `tools/neovim` and the installers: the platforms' installer lists (in sort order, system installer first, and the script names sort the same way), enabled per layer combination (all but docker `none`), the method per platform, `true` follows the platform order and skips an installer the flag does not support, failures (a method not in `spec.value`, also in an inactive layer; not an installer of the platform; `true` with none; mise without `tools/mise`; an integer; a platform without installers), `true` only for `tools/*`, `apps/*`, `packages/*` (and a map `spec.value` required), the package data rules, the state file of each installer per platform (none for an unused one), the scripts (`bash -n`, the packages, the hash of the state lines, empty when unused); the apply path only in the sandbox (only the system installer's file and script managed, the state file equals a fresh render, `mise` and `nvim` on `PATH`, `diff` shows a removed line, nothing managed with both off, a method the platform lacks fails `managed`; on debian / ubuntu an apply with `tools/neovim: mise` that kdf-verify.sh passes and where `zsh -i -c 'command -v nvim && nvim --version'` finds the nvim of mise, all run from a project that pins another neovim (kdf-verify.sh started without `XDG_CONFIG_HOME`, as CI runs it; the reference `mise which nvim` with another `XDG_CONFIG_HOME` exported), and an apply with every `XDG_*` outside the home that still writes `~/.config/mise` and `~/.local/share/mise`, where `zsh -i` finds the nvim of mise, and kdf-verify.sh passing when run from an interactive zsh where mise is already active; on alpine that method fails `managed`); also the alpine exclusion of the mise method of `tools/neovim` (`true` skips it, naming it fails with the reason), a method without an install script yet (`zinit`), the mise lookup of the script (found in `~/.local/bin` off `PATH`, a message when nowhere), and the `excludePlatforms` / `excludeReason` checks of `validateAll` on a disabled flag (unknown platform name, not a list, not strings, empty or non-string reason, one without the other) |

On the host the marker is missing, so the apply path is skipped. In the sandbox the same scripts
are at `~/.local/share/chezmoi/tests/`:

```shell
mise run sandbox:start alpine --apply </dev/null
docker exec kdf-sandbox-alpine-docker bash .local/share/chezmoi/tests/source/run-all.sh
```

`kdf-verify.sh` (no arguments; `apply` installs it in `~/.local/bin`, from
`home/dot_local/bin/executable_kdf-verify.sh.tmpl`) checks the real home after a real
`chezmoi init --apply`, from any directory. It prints three parts and a summary:

1. **Information** (no checks): the platform, profile name and variant filled in at apply time
   through the settings helpers, host, user, `$HOME`, the chezmoi config path, the marker, and
   chezmoi's path and version when it is on `PATH`.
2. **Expected data**: the answers saved in `chezmoi.yaml` equal the filled-in ones, then one
   check per `KDF_VERIFY_EXPECT_*` variable that is set (SKIP when unset or empty):

   | Variable | Example |
   |---|---|
   | `KDF_VERIFY_EXPECT_PLATFORM` | `linux/ubuntu` |
   | `KDF_VERIFY_EXPECT_PROFILE_NAME` | `actions` |
   | `KDF_VERIFY_EXPECT_PROFILE_VARIANT` | `full` |

   The filled-in answers come from the same data chezmoi saved, so only these variables catch a
   wrong detection or a misspelled `--promptString` (`varient=full` applies the default variant).
   CI sets all three per job.
3. **Feature flags**: every enabled flag (`cdata/featureFlags/helpers/list`) with its description,
   and under it the checks of its verify file, `home/.featureFlags/<flag>/verify.tmpl` (read with
   `content`, `optional`); a flag without one is listed as having no checks. The disabled flags
   are listed, not checked: disabling a flag leaves an applied file in place.
   - `shell/zsh`: `~/.zshrc` has the header and the sections of the managed file, passes
     `zsh -n`, starts an interactive zsh without output and runs to its end; with `tools/mise`,
     mise is active in it (`MISE_SHELL` is `zsh`).
   - `vcs/git`: `~/.gitconfig` has the vcs/git block, no template text, git reads it, and
     `core.editor` / `init.defaultBranch` equal the settings filled in at apply time, the fixed
     keys are set.
   - `tools/mise`, `tools/neovim`: the install method (note), the command is on `PATH` (for
     `tools/neovim` with the mise method: `mise which nvim`, and with `shell/zsh` the `nvim` of an
     interactive zsh is that one, started with the caller's `PATH` without the mise shims and install
     directories; mise and that zsh start in `/`, so the mise config of a project
     the caller is in does not change them), `--version` runs, and the state file of that
     installer lists the flag.
   - `kamontat/directory`, `smartertravel/directory`: `~/<root>/<name>` is a directory and
     `~/.local/share/kdf/directories.txt` has its line (chezmoi already manages the file; the
     check ties the record to the folder). `config/directories` has no checks.

Then `<n> passed, <n> failed, <n> skipped` and `apply verified` (status 0) or
`apply verification FAILED` (status 1). Status 2: an argument, a missing helper file, or no
marker. Colors only when stdout is a terminal and `NO_COLOR` is unset.

The report helpers (sections, aligned PASS / FAIL / SKIP lines, counts, colors) are in
`~/.local/bin/.kdf-utils/report.sh` (from `home/dot_local/bin/dot_kdf-utils/`): sourced, not
run, by kdf-verify.sh from its own directory, and meant for later `kdf-*` commands too. Like the
script they have no flag and are managed only where the host guard allows. A verify file uses
`kdf_check <name> <expected> <actual>`, `kdf_skip <name> <reason>` and `kdf_note <text>`.

It does not call chezmoi other than for its version (it also works after `--purge-binary`), so it
checks the shape of `~/.zshrc`, not that it equals a fresh render; `04-shell-zsh.sh` compares
those on its apply path, and CI runs `chezmoi verify` for every managed target. It writes nothing
itself, but the zsh it starts writes what any zsh start writes (`~/.zcompdump`). It refuses to run
without the marker:

```shell
docker exec kdf-sandbox-alpine-docker .local/bin/kdf-verify.sh
docker exec -e KDF_VERIFY_EXPECT_PROFILE_VARIANT=lite kdf-sandbox-alpine-docker .local/bin/kdf-verify.sh
```

### CI

`.github/workflows/main.yaml` runs on a pull request into `main` or `feat/v2-redesign` (only those
two bases for now, until v2 is on `main`) and on a push to `main` or `feat/v2-redesign`. It has three
jobs on `ubuntu-latest`. The names `lite` and `full` are the required status checks of the default
branch, so both report on every run; the one that does not match the event is skipped, which
counts as passed. `lint` runs on every run and is not a required check.

| Job | Runs on | Profile | Command |
|---|---|---|---|
| `lite` | a pull request | `actions/lite` on `linux/ubuntu` | scenario 6 in [`docs/REDESIGN.md`](docs/REDESIGN.md#commands-per-scenario) |
| `full` | a push | `actions/full` on `linux/ubuntu` | scenario 7 |
| `lint` | both | | MegaLinter, see [Linters](#linters) |

`lite` and `full` run the same steps on a fresh runner, in this order:

1. Install zsh (not in the runner image) and chezmoi at the version in `.chezmoiversion`. The
   runner image has a world-writable `/usr/share/zsh`, and the `compinit` in Ubuntu's
   `/etc/zsh/zshrc` (it runs before `~/.zshrc`, on Ubuntu only) aborts on that; the step sets the
   normal modes (`chmod -R go-w`) and checks them with `compaudit`.
2. Both suites **without** the marker: the host guard holds on the runner as on any machine.
3. `sudo touch /etc/kdf-sandbox`: from here the runner counts as a sandbox.
4. `tests/source/run-all.sh` again: now the apply path runs (isolated destination).
5. `chezmoi init --apply --force` on the runner's real home (no `--purge-binary`: chezmoi stays
   for the next step). The profile is detected from `GITHUB_ACTIONS`, not forced.
6. `chezmoi verify --exclude scripts` with the same source: every managed target must equal what
   the source renders (contents, mode, type), byte for byte; any difference fails the job (see
   [`tests/chezmoi`](tests/chezmoi/README.md) 11). Scripts are left out: they are not files, a
   plain `run_` script always counts as not applied (12), and kdf-verify.sh checks what they do.
7. `~/.local/bin/kdf-verify.sh`, installed by that apply, with `KDF_VERIFY_EXPECT_PLATFORM`,
   `KDF_VERIFY_EXPECT_PROFILE_NAME` and `KDF_VERIFY_EXPECT_PROFILE_VARIANT` set to the job's
   `linux/ubuntu`, `actions` and variant.

`tests/source/08-ci-linters.sh` checks the triggers, these steps and the lint setup. Check a
workflow change before pushing:

```shell
mise run linters   # actionlint also runs shellcheck on every `run:`
## rehearse the apply and both verifications in the sandbox
mise run sandbox:start ubuntu actions --apply </dev/null
docker exec kdf-sandbox-ubuntu-actions chezmoi verify --exclude scripts
docker exec -e KDF_VERIFY_EXPECT_PLATFORM=linux/ubuntu -e KDF_VERIFY_EXPECT_PROFILE_NAME=actions \
  -e KDF_VERIFY_EXPECT_PROFILE_VARIANT=lite kdf-sandbox-ubuntu-actions .local/bin/kdf-verify.sh
mise run sandbox:stop ubuntu actions
```

### Linters

The job `lint` runs [MegaLinter](https://megalinter.io) (flavor `documentation`, action pinned to
a commit) with `.mega-linter.yml`, the only place for MegaLinter settings (the workflow passes it
no `env` or `with:`). It is opt-in: exactly four linters run, each with its config file in
`.github/linters/` (MegaLinter's default `LINTER_RULES_PATH`; it looks at the repository root
first, so no linter config goes there). Go templates (`*.tmpl`) are not linted.

| Linter | Files | Config |
|---|---|---|
| actionlint | `.github/workflows/*` (and shellcheck on every `run:`) | defaults |
| shellcheck | `*.sh`, `*.bash`, `*.dash`, `*.ksh` (not a file without extension, whatever its shebang) | defaults, `--external-sources` |
| yamllint | `*.yml`, `*.yaml` | `.github/linters/.yamllint.yml`: the YAML rules of [AGENTS.md](AGENTS.md) |
| markdownlint | `*.md` less `.markdownlintignore` (`CHANGELOG.md`, generated) | `.github/linters/.markdownlint.yaml` |

```shell
mise run linters                 # all four, status 1 when any fails (each one still runs)
mise run linters:yamllint        # one: actionlint, shellcheck, yamllint, markdownlint
```

The tasks source `.mise/lib/linters.sh`, which picks the files the way MegaLinter does (tracked files
plus new ones git does not ignore). mise installs the linters at the versions pinned in
`.mise/config.toml`, the versions in the MegaLinter image of the pinned release
(`ghcr.io/oxsecurity/megalinter-documentation:<tag>`). For v10.2.0: actionlint 1.7.12,
shellcheck 0.11.0, yamllint 1.38.0, markdownlint-cli 0.49.1. shellcheck stays at 0.11.0 although
0.12.0 is out: it moves to 0.12.0 with the first MegaLinter release that ships it. yamllint comes
through mise's `pypi` backend and markdownlint-cli through `npm`: they need uv (or pipx) and node
from your global mise config or `PATH`.

Two checks keep these pins in step with CI:

- `tests/source/08-ci-linters.sh` (offline): `.mise/config.toml` names the tag of the action's
  comment.
- The first step of the job `lint`, `.mise/tasks/linters/pins.sh` (needs GitHub and docker,
  so it is not in `tests/`; the test runs it with stubs): the pinned commit is the commit of its
  tag, the action at that commit runs the image `.mise/config.toml` names, and that image has the
  four versions `.mise/config.toml` pins. Run it locally with `mise run linters:pins`.

When the action moves to another release (Dependabot), both fail until `.mise/config.toml` names
the new tag and its versions; the image prints them:

```shell
docker run --rm --entrypoint sh ghcr.io/oxsecurity/megalinter-documentation:v10.2.0 -c \
  'actionlint -version; shellcheck --version; yamllint --version; markdownlint --version'
```

Rules turned off, and why, are commented in the config files; yamllint's comment and truthy rules
are raised from warnings to errors so they fail. The ones yamllint cannot check (a flow list on
one line with scalars only, no comment at the end of a field's line) stay review rules. An inline
directive is for one line or one file, with its reason next to it (see [AGENTS.md](AGENTS.md)).

## Next

- Add managed files one flag at a time (see [Add a flag](#add-a-flag)).
- Not built: flag `conflicts`, `content`, the `apps/*` and `packages/*` flags and the zinit
  installer (each waits for its first flag), secrets (see `docs/REDESIGN.md`).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).
