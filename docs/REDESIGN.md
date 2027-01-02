# Redesign: chezmoidata v2

> Status: **in progress**. The data lives in `home/.chezmoidata/`; `docs/data-v1.yaml` is the v1
> data dump, for comparison. chezmoi behavior the design relies on: `tests/chezmoi/`. Try it only
> in the sandbox: `docs/SANDBOX.md`.
>
> Built: data layers, profiles and variants, the feature flag model with its helpers, flag content
> (`home/.featureFlags/`), the flag spec, global settings helpers, and the flags `shell/zsh`,
> `vcs/git` and the project folders (`config/directories`, `kamontat/directory`,
> `smartertravel/directory`).
> Flags are added one at a time; a flag is defined only when something reads it. Sections marked
> **not built** are still a proposal. Next: [Tools, apps and packages](#tools-apps-and-packages)
> (installs), then [Secrets](#secrets). Flag names in the v1 sections and in proposals that are not
> built keep their v1 form (`nvim::cli:install`); they get a `<namespace>/<name>` name when built.

## Goal

1. **Feature flag first.** Every optional behavior (install a tool, render a config file, add a
   package) is driven by a feature flag, not by a separate config key per profile.
2. **Flags can carry settings.** A flag is not only on/off; it can hold a value and settings that
   templates read when the flag is enabled.
3. **One merge model.** Flags and global settings resolve the same way:
   `_base` → `_dynamic.<platform>.<name>` → `_dynamic.<platform>.<name>/<variant>` → `_overrides`,
   later wins.
4. **Provable coverage.** We can show (and test in CI) that the design handles every
   profile × platform × flag combination.
5. **Replace lite/full mode** with profile variants (`machine/full`, `docker/lite`, ...), chosen at
   `init` and saved in config.

## Current state (v1)

| Area | Where | How it works |
|---|---|---|
| Constants | `.chezmoidata/_constants.yaml` | Lists `profiles`, `platforms`, `configs` |
| Base data | `.chezmoidata/_base.yaml`, `_base-definitions.*.yaml` | `_base.{settings,definitions,preferences,dependencies}` |
| Profile data | `.chezmoidata/<profile>.<platform>.yaml` | Top-level key `<profile>: { <platform>: {...} }` |
| User input | `.chezmoi.yaml.tmpl` | Prompts profile, platform, `age`, `onepassword`, flags; caches into `_global` and `_overrides.settings` |
| Data lookup | `global/helpers/getData` | `_base` + `<profile>.<platform>` (deep merge, **lists concatenate**) + `_overrides` (**lists replace**) |
| Flag enabled? | `featureFlags/internal/isEnable` | `has <flag> settings.featureFlags` (a **list**) |
| Flag definition | `definitions.featureFlags.<flag>` | `whenEnable` / `whenDisable` with `type: string \| file \| opRead \| opDoc` |
| Flag content | `.content/flags/<flag>/<name>[.age\|.tmpl\|.txt]` | Read by `featureFlags/internal/parseFile` |
| Flag packages | `dependencies.<manager>.flags.<flag>.{taps,packages,casks}` | Merged by `featureFlags/helpers/packages` |
| Lite / full | README | Lite = `age=false, onepassword=false`; full = both `true` (prompted) |

## Problems found in v1

These are the gaps the v2 design must answer.

1. **A flag cannot be turned off by a more specific layer.** `settings.featureFlags` is a list and
   lists concatenate, so a flag enabled in `_base` (e.g. `git::personal:config`) is on for every
   profile.
2. **Lists cannot be removed, only added.** The same concatenation broke the alpine docker build:
   the `_base` brew mapping for `nvim::cli:install` was merged into `docker.linux/alpine`, so the brew
   script rendered on a platform without Homebrew. The fix (`brew.settings.enabled: false`) is a
   workaround, not a model.
3. **Merge rules differ by layer.** `profile` concatenates lists; `_overrides` replaces them. A
   reader has to know which layer a value comes from to predict the result.
4. **Secrets silently become empty.** `opRead` / `opDoc` / `.age` return `""` when 1Password / age is
   disabled. An enabled flag can render an empty config without any warning.
5. **No flag dependencies.** `git::onepassword:config` only makes sense with 1Password on;
   `nvim::plugins:install` only with `nvim::cli:install`. Nothing enforces or documents this.
6. **Flag-to-package mapping is per manager, but the platform decides the manager.** Mapping
   lives in `_base` for brew and in the alpine file for apk; there is no single place that says
   "flag X installs package Y on every platform".
7. **Settings and flags are separate systems.** `age` / `onepassword` are booleans in `settings`,
   while everything else is a flag. Lite/full mode is defined by those two settings only in the README.
8. **Dependency changes are invisible.** Package lists only exist inside `run_onchange_` scripts,
   and scripts are now excluded from `chezmoi diff` / `chezmoi status` (`diff.exclude` and
   `status.exclude` in `.chezmoi.yaml.tmpl`) because the script diff is noisy. So when data or a
   flag changes, nothing shows which packages will be added or removed.
9. **No coverage proof.** CI applies only `actions` + `linux/ubuntu`; docker builds are the only
   test for other platforms (that is how the alpine bug reached a release).

## Proposed design (v2)

### Data layers

```yaml
_definitions:          # schema: what can exist (profiles, variants, platforms, flags)
_base:                 # values for everyone
_dynamic:              # values per environment, grouped by platform
  <platform>:          # darwin | linux/debian | linux/ubuntu | linux/alpine
    <name>:            # profile name: machine | docker | actions
      <same shape as _base>
    <name>/<variant>:  # profile variant: none | minimal | lite | full
      <same shape as _base>
_overrides:            # runtime values: prompts cached in chezmoi.yaml or --override-data-file
  <same shape as _base>
chezmoi: {}            # managed by chezmoi
```

Lookup order, later wins:

```text
_base < _dynamic.<platform>.<name> < _dynamic.<platform>.<name>/<variant> < _overrides
```

Example:

```yaml
_dynamic:
  linux/debian:
    machine:          # shared by every machine variant on debian
      featureFlags:
        a: { value: true }
    machine/lite:     # what this variant changes
      featureFlags:
        b: { value: true }
    machine/full:
      featureFlags:
        b: { value: true, settings: { size: 2 } }
        c: { value: true }
```

- Grouping by platform keeps each platform's config in one place. The cost is that shared variant
  data (e.g. `machine/full` secrets) is repeated per platform; the schema check in
  [Proving coverage](#proving-coverage) keeps platforms from drifting apart.
- Platform keys and variant keys both contain `/`; `dig` handles them as plain keys (test 10).
- If `_dynamic.<platform>.<name>/<variant>` does not exist, rendering **fails** with a clear message
  instead of skipping the layer (otherwise `full` would silently install `lite`). Test 10.

### Feature flag model

Flags move from a **list** to a **map**, so every layer can set a value:

```yaml
## home/.chezmoidata/_definitions/featureFlags/<namespace>.yaml
_definitions:
  featureFlags:
    shell/zsh:
      description: Core zsh config (~/.zshrc)
      requires: []            # other flags that must be enabled
      spec:                   # type, default and choices of the value and each setting
        value:
          type: bool          # bool | int | str
          default: false
        settings:
          keymap:
            type: str
            default: auto
            choices:          # a list, or a map from each choice to its fixed data
              auto: {}
              emacs:
                bindkey: -e
              vi:
                bindkey: -v
          history.shared:     # setting name history.shared, in the setting group history
            type: bool
            default: true
          history.size:
            type: int
            default: 1000
          paths:
            type: list        # list | map, with items: bool | int | str
            items: str
            default: []

## home/.chezmoidata/_base.yaml, dynamic/<platform>.yaml, or _overrides in chezmoi.yaml
_base:
  featureFlags:
    shell/zsh:
      value: true
      settings:
        history.size: 5000    # history.shared keeps its default
```

Naming:

- A flag is `<namespace>/<name>`: lowercase letters, digits and `-`. The name is also the
  directory of its content (`home/.featureFlags/<namespace>/<name>/`), so it has to be a valid
  path on every platform; `::` (v1) is not, `:` is forbidden in Windows file names. No converter
  sits between the name and the directory.
- A flag cannot be the directory of another flag (`shell/zsh` next to `shell/zsh/extra`).
- The namespace is a topic for a generic flag (`shell/zsh`, `vcs/git`) and the group's name for a
  flag specific to a person or an organization: `<group-name>/<name>`, such as `kamontat/git`,
  `kamontat/ssh` or `smartertravel/aws`.
- A list setting has a plural key (`paths`, `pathPrefixes`), a single value a singular one. A
  choice is a string with named values (`title.mode: none | path`) rather than a boolean.
- A flag is defined when something reads it, not before.

Resolution for flag `F` (built: `home/.chezmoitemplates/cdata/featureFlags/`, tested by
`tests/source/02-feature-flags.sh`):

1. Start from the defaults in `_definitions.featureFlags.F.spec` ([Flag spec](#flag-spec)):
   `spec.value.default` and `spec.settings.<setting name>.default`.
2. Apply `_base.featureFlags.F`, then `_dynamic.<platform>.<name>.featureFlags.F`, then
   `_dynamic.<platform>.<name>/<variant>.featureFlags.F`, then `_overrides.featureFlags.F`; later
   wins. `value` is replaced. `settings` merges per setting name; each flag setting (a scalar, a
   list or a map) is replaced as a whole by a later layer. Inside one layer chezmoi has already
   merged maps deep (several data files of the layer; `_overrides` in `chezmoi.yaml` and
   `--override-data`), so a map setting set twice there is the union of both
   (`tests/chezmoi/02-merge-maps-and-lists.sh`).
3. **Value** is a scalar: boolean, integer or string. A number without a fraction is an integer
   however it was written (`2`, `2.0`, YAML or JSON) and comes out as `2`; any other number (`2.5`)
   is rejected.
4. **Settings** is a flat map from setting name to flag setting. A setting name is 1 to 3 parts
   joined by a dot (`history.size`); the parts before the last are its setting group. A flag
   setting is a boolean, an integer, a string, a list of them, or a map of them (keys without a
   dot), of the type its spec declares. A layer can only set the setting names that
   `_definitions.featureFlags.F.spec.settings` defines, written the same way: a nested map
   (`history: {size: 1}`) is not a setting name.
5. **Enabled**: disabled when `value` is `false`, `0` or `""`; enabled otherwise. So the strings
   `"false"` and `"0"` are enabled, and so is `-1`.
6. Rendering fails, naming the flag, the layer and the allowed forms, when: `F` is not in
   `_definitions`; a layer breaks rule 3 or 4, or has a key other than `value` / `settings`; a
   value or a setting has another type than its [spec](#flag-spec) or is outside its choices; `F`
   is enabled and a flag in its `requires` is not (checked through the whole chain; a cycle fails
   too).

Templates read flags only through the helpers (all take `(dict "context" . "flag" "<flag>")`;
all but the `get*File` helpers return JSON, so pipe to `fromJson`):

| Helper | Returns |
|---|---|
| `cdata/featureFlags/helpers/getObj` | `{name, description, enabled, value, settings, requires, spec}` |
| `cdata/featureFlags/helpers/isEnabled` | `true` / `false` |
| `cdata/featureFlags/helpers/isDisabled` | `true` / `false` (the opposite of `isEnabled`) |
| `cdata/featureFlags/helpers/getVal` | the value |
| `cdata/featureFlags/helpers/getSetting` (`"key" "<key>"`, optional `"type" "boolean\|integer\|string\|list\|map"`, or `bool\|int\|str`) | one setting by setting name (`history.size`); a list stays a list; fails on another type when `type` is given |
| `cdata/featureFlags/helpers/getSpec` (`"key" "value"` or `"key" "settings.<setting name>"`) | fixed data of the current choice of map choices; nothing for list choices or an off value ([Flag spec](#flag-spec)) |
| `cdata/featureFlags/helpers/getFile` (`"name" "<file without extension>"`) | plain text of a content file of the flag, whether the flag is enabled or not |
| `cdata/featureFlags/helpers/getEnabledFile`, `getDisabledFile` (same keys as `getFile`) | `getFile`, but nothing while the flag is disabled (enabled) |

Integers come back as `int64`; sprig functions that need `int` (`until`, `repeat`) take `(int $n)`.

Only the `internal/` templates read the raw layers; managed templates go through `helpers/`.
`cdata/featureFlags/helpers/validate` checks every flag name in `_definitions` (naming rules
above) and every `featureFlags` entry of every layer, active or not (name is defined, value /
settings rules). `.chezmoiignore` calls it once per command, so a
misspelled flag name in any layer fails `apply` / `diff` / `status` / `managed`.

A managed target of a disabled flag is not ignored: its template calls `abortEmpty`, so it renders
empty and chezmoi removes the file (also one it did not write) or does not run the script
(`tests/chezmoi/14-abort-empty.sh`). `.chezmoiignore` lists a target only when `abortEmpty`
cannot do it.

#### Flag content

What a flag writes lives next to it, not in `.chezmoitemplates` (which holds logic only):

```text
home/.featureFlags/<namespace>/<name>/<file>.<ext>
home/.featureFlags/shell/zsh/general-history.tmpl
home/.featureFlags/shell/zsh/cleanup-compinit.tmpl
```

The flag directory is flat: files are grouped by a name prefix, not by sub-directories.

`getFile` looks for `<name>.tmpl` (rendered with the root data as `.`), then `<name>.txt`, then
`<name>` (both included as is). It fails when no file matches, when the flag is not defined and
when the name has a directory or an extension. A target file is assembled from the content of one or
more flags, in a fixed order: `home/dot_zshrc.tmpl` lists the parts of `shell/zsh`, and a later
flag adds its own part from its own directory. Zsh code that reacts to another flag stays a part of
`shell/zsh`, read in its own `if` block for that flag: `tools-mise` (`mise activate zsh`, aliases
`m`, `mr`) only while `tools/mise` is enabled, `tools-neovim` (alias `v`) only while `tools/neovim`
is enabled. `home/dot_gitconfig.tmpl` has one block per flag
(`vcs/git` today), each rendered only while its flag is enabled, so a later flag of another
namespace (a group flag such as `kamontat/git`, a user identity) works alone or next to `vcs/git`.

Not built: `conflicts`; encrypted content (`.age`) and 1Password references
([Secrets](#secrets)).

#### Flag spec

Built in `home/.chezmoitemplates/cdata/featureFlags/` (`internal/definition`,
`definitionSettings`, `validateChoices`, `choicesAllow`, the checks in `validate` and
`validateSettings`, and `helpers/getSpec`), tested by `tests/source/02-feature-flags.sh`; first user:
`shell/zsh`: `keymap` has map choices (each keymap with its `bindkey` option, read by
`general-bind.tmpl` through `helpers/getSpec`), `title.mode` list choices.

`spec` declares the flag value and every flag setting: its type, its default and, optionally,
its choices. Like `description` and `requires`, it lives only in `_definitions`: layers set
`value` and `settings` (rule 6), never `spec`. The defaults of the spec are the first layer of
the flag; there is no other `default` block.

```yaml
_definitions:
  featureFlags:
    shell/zsh:
      description: Core zsh config
      spec:
        value:
          type: bool
          default: false
        settings:
          ## map choices: the allowed values, each with fixed data (the option of `bindkey`)
          keymap:
            type: str
            default: auto
            choices:
              auto: {}
              emacs:
                bindkey: -e
              vi:
                bindkey: -v
          ## a setting name with a setting group: history.size
          history.size:
            type: int
            default: 1000
          paths:
            type: list
            items: str
            default: []
          ## list choices: the allowed values, nothing attached
          title.mode:
            type: str
            default: path
            choices: [none, path]
    tools/aws:
      spec:
        ## map choices: the install methods, each with fixed data (the package name)
        value:
          type: str
          default: false
          choices:
            brew: awscli
            apk: aws-cli
            mise: aws-cli
```

- `spec.value` is `{type, default, choices?}`; `type` is `bool`, `int` or `str`. `false`, `0`
  and `""` (off) are allowed for any type, never listed in `choices`, and a common default.
- `spec.settings` maps each setting name to a flag setting: a map with `type` (`bool`, `int`,
  `str`, `list`, `map`), `default`, and `choices` (`int` and `str`) or `items` (`list` and `map`,
  required: `bool`, `int` or `str`, the type of each item; a `map` setting has free string keys
  without a dot). A setting name is 1 to 3 parts joined by a dot, and never also a setting group
  (`title` next to `title.mode` fails).
- A flag setting keeps its declared type in every layer; a list or map item keeps its `items` type.
- `choices` is a **list** when the choice is all there is, a **map** when each choice carries
  fixed data.
  - List items are values of the declared type (`3` is not `"3"`).
  - A map key is an allowed value, so map choices need `type: str`; its map value is a scalar
    (`brew: awscli`) or a map of fixed data (`brew: {name: awscli, tap: aws/tap}` in block form).
    That inner map holds scalars or lists of scalars, no deeper map; `{}` when a choice has no
    data.
- Rendering fails, naming the flag, the layer and the allowed values, when a layer sets a value or
  a setting of another type or outside its choices. The defaults are checked the same way.
- Templates read the data of the chosen value with `cdata/featureFlags/helpers/getSpec`
  (`"key" "value"` or `"key" "settings.<setting name>"`): the map value of the current choice, or
  nothing for list choices (and for an off value). `helpers/getObj` returns the spec as `spec`.
- Empty choices (`[]` or `{}`) fail. An off value in `spec.value.choices` (`0`, `""`) fails,
  also as a map key (YAML `false:` and `0:` become the keys `"false"` and `"0"`). A `bool` value
  or setting has no choices.
- `true` is allowed for a `tools/*`, `apps/*` or `packages/*` flag (the installer pick of
  [Tools, apps and packages](#tools-apps-and-packages)), which needs `type: str` and map
  `choices`; any other flag that is not `bool` fails on `true` (built in `internal/validate`).
- In the data of a method of a `tools/*`, `apps/*` or `packages/*` flag (a map), `name`,
  `extrepo` (apt), `excludePlatforms` and `excludeReason` are reserved keys read by
  `cdata/dependencies/`; `excludePlatforms` and `excludeReason` are checked for every such flag,
  enabled or not (`internal/validateInstallSpec`, from `internal/definition`). In the choices of
  any other flag they are plain data.

### Global settings

Same layers and the same merge as flags. Built in `home/.chezmoitemplates/cdata/settings/`
(tested by `tests/source/03-settings.sh`); every helper takes `(dict "context" .)`:

| Helper | Returns |
|---|---|
| `cdata/settings/helpers/getPlatform` | plain string, e.g. `linux/alpine` |
| `cdata/settings/helpers/getProfile` | plain string, e.g. `docker` |
| `cdata/settings/helpers/getVariant` | plain string, e.g. `lite` |
| `cdata/settings/helpers/getVal` (`"key" "a.b"` or a list of keys, optional `"default"`) | JSON of `settings.<key>` merged over `_base` < `_dynamic.<platform>.<name>` < `<name>/<variant>` < `_overrides`; fails when no layer sets it and no default is given |

`platform`, `profile.name` and `profile.variant` select the `_dynamic` layers, so they are read
from `_overrides.settings` (saved by `chezmoi init`) and cannot be set by `_base` or `_dynamic`.

What stays in `settings`: `profile.name`, `profile.variant`, `platform`, and per-installer
behavior (`autoupdate`, `binpath`). The v1 `age` / `onepassword` settings do not become flags; the
variant decides them (see [Secrets](#secrets)).

### Merge rules (one table for every layer)

| Type | Every layer (`_base` → `<name>` → `<name>/<variant>` → `_overrides`) |
|---|---|
| map + map | merge per key, later layer wins |
| scalar | later layer wins |
| list | **replaced** by the later layer (chezmoi native, test 02) |

- One rule for every layer, the same one `--override-data` / `--override-data-file` already follow.
- A layer that sets a list must repeat the items it keeps from the layers before it. This also
  answers problems 1 and 2: flags are a map (`flag: {value: false}` turns one off), and a later
  layer drops a list item by not repeating it.
- Not built: concatenating lists across layers, and `$remove` / `$append`.

### Tools, apps and packages

**Built for `tools/*`** (`tools/mise`, `tools/neovim`; tested by `tests/source/11-installs.sh`):
`_definitions.platforms.<platform>.installers` (`home/.chezmoidata/_definitions/platforms.yaml`),
the method pick and its checks (`cdata/dependencies/helpers/getMethod`), one state file and one script
per installer for brew, apt, apk and mise (`cdata/dependencies/helpers/<installer>`). Not built:
`apps/*`, `packages/*` and the zinit installer, each with its first flag. Replaces the v1 lists
per package manager (`dependencies.<manager>.flags.<flag>`) and problem 6: one flag per thing to
install, and the flag says how.

Namespaces:

| Namespace | What | Example |
|---|---|---|
| `tools/*` | command-line tools and shell plugins (like a brew formula) | `tools/aws`, `tools/neovim`, `tools/zsh-autosuggestions` |
| `apps/*` | desktop apps (like a brew cask); off on `docker` and `actions` | `apps/orbstack` |
| `packages/*` | fonts and background services | `packages/nerd-font`, `packages/colima` |

A flag of these namespaces installs **and** holds the generic config of what it installs
(`tools/aws` may write `~/.aws/config` defaults). Config that should not be part of the default
flag, such as a company's settings, is a separate flag in the group's namespace that requires it:
`smartertravel/aws` requires `tools/aws`.

**Value is the install method** (a string choice; `""` or `false` is off):

```yaml
_base:
  featureFlags:
    tools/aws:
      ## the first installer of the platform that tools/aws supports (brew on darwin, apk on alpine)
      value: true
      settings:
        ## extra settings stay in settings
        version: latest
    tools/kubectl:
      ## always mise, on every platform
      value: mise
```

- One method per flag, never a list. `true` picks the first installer of
  `_definitions.platforms.<platform>.installers` that the flag supports, so `_base` can enable a
  tool once for every platform; a string names the method.
- Rendering fails when the method is not supported by the flag, or not available on the platform.

**The supported methods are the flag's `spec.value.choices`** ([Flag spec](#flag-spec)), a map
from method to the package name for that method; `spec.value.type` is `str`. For these
namespaces `true` is allowed too, as the installer pick above:

```yaml
_definitions:
  featureFlags:
    tools/aws:
      description: AWS CLI, with the generic ~/.aws/config
      spec:
        value:
          type: str
          default: false
          ## <method>: <package name for that method>
          choices:
            brew: awscli
            apk: aws-cli
            mise: aws-cli
        settings:
          version:
            type: str
            default: latest
```

**Installers per platform**, in the order `true` tries them:

```yaml
_definitions:
  platforms:
    darwin:
      installers: [brew, mise, zinit]
    linux/ubuntu:
      installers: [apt, mise, zinit]
    linux/debian:
      installers: [apt, mise, zinit]
    linux/alpine:
      installers: [apk, mise, zinit]
```

**One script per installer**, each with its own state file
([Visible script state](#visible-script-state)): the script lists every enabled flag whose method is
that installer. An installer with no flag renders no script and no file.

**Bootstrap order.** `mise` and `zinit` are tools too (`tools/mise` installed by brew or apk), so
installers run in a fixed order: the system installer (`brew`, `apt`, `apk`) first, then `mise`,
then `zinit`. A flag whose method is `mise` requires `tools/mise` (checked like `requires`).

Built as: every install script is `run_onchange_after_dependencies-<installer>.sh`, and chezmoi
runs scripts in the order of their names, so `dependencies-apk`, `-apt` and `-brew` run before
`dependencies-mise` (and a later `dependencies-zinit`). Each platform lists its installers in that
same sort order (system installer first), checked by `tests/source/11-installs.sh`; a new installer
whose name breaks the order needs a different name. The scripts install only what is missing and
never upgrade or remove.

**A method that does not work on a platform** is excluded there in its data:

```yaml
    tools/neovim:
      spec:
        value:
          mise:
            name: neovim
            ## platform names: keys of _definitions.platforms
            excludePlatforms: [linux/alpine]
            excludeReason: mise installs the glibc build of neovim, and there is no musl build
              for alpine
```

- `excludePlatforms` is a non-empty list of platform names, each a key of `_definitions.platforms`
  (`linux/alpine`, not `alpine`; an empty list is malformed, like empty choices: drop both
  keys instead); `excludeReason` is a non-empty string. Each needs the other.
  Checked for every install flag, enabled or not, by `helpers/validate` (and whenever the flag is
  resolved); the error names the flag, the method and the known platforms.
- On an excluded platform, `true` skips the method and naming it fails with the reason
  (`cdata/dependencies/helpers/getMethod`).

`tools/mise` is installed with brew (darwin), apk (alpine, community repository) and apt on
debian / ubuntu. mise is not in the Debian or Ubuntu archive: the documented apt install
(<https://mise.jdx.dev/installing-mise.html>, Debian 11+, Ubuntu 22.04+) enables the mise
repository with `extrepo` (Debian's tool for third-party repositories, in Debian and Ubuntu).
`spec.value.choices.apt` carries it as data (`{name: mise, extrepo: mise}`) and the apt script runs
`extrepo enable` before installing, so mise stays with the system package manager like every
other apt package. The other documented path, the `mise.run` script into `~/.local/bin`, is not
an installer of the platform and would need its own update path; the Ubuntu-only PPA needs 26.04+.

**mise in the shell.** With `shell/zsh` enabled, `~/.zshrc` activates mise while `tools/mise` is
enabled: `eval "$(mise activate zsh)"`, the form mise documents for `~/.zshrc`
(<https://mise.jdx.dev/cli/activate.html>), so the tools of the flags with method `mise` are on
`PATH` in an interactive zsh. mise is found like the install script finds it: the first
executable file on `PATH` (as `command -v`), then `cdata/dependencies/helpers/getLocations`; while it
is not installed the block does nothing.

Why activation and not shims (`mise activate zsh --shims`): `~/.zshrc` runs only in interactive
shells, where activation is what mise recommends (it also follows the mise config of each
directory). Shims are for non-interactive shells, and would need `~/.zprofile` or `~/.zshenv`,
which no flag manages. Scripts use `mise exec -- <tool>`.

### Secrets

**Not built.** Decision: the profile variant decides whether encrypted content (`.age`) is
decrypted and 1Password is read; there are no `secret/*` flags. `full` reads secrets (1Password
only on `machine/full`, where the app runs); `none`, `minimal` and `lite` do not.

Still open (problem 4): a flag that needs a secret on a variant without secrets should **fail**
instead of rendering empty, or mark that content `optional` to keep the silent behavior on purpose.
Flags waiting for this: git signing and the 1Password git config, the ssh hosts and the 1Password
ssh agent, the kube and aws configs that hold credentials.

### Visible script state

`chezmoi diff` and `chezmoi status` show a changed `run_onchange_` script as a whole new file,
not as a diff against the version that last ran (pinned by
`tests/chezmoi/13-run-onchange-diff-whole-script.sh`). So every script in `.chezmoiscripts/`
writes the data it is rendered from (the **resolved** list) into a plain-text, managed state file
under `~/.local/share/kdf/` (a managed record, not a cache: `~/.cache` can be wiped). It is a
normal target file, so `chezmoi diff` and `chezmoi status` show the change as `+` / `-` lines even
with scripts excluded. Built for `config/directories` (`directories.txt`, see README); the
dependency scripts below are the next users.

One state file per script, never one file shared by several scripts. It is named after the script
without `run_`, `once_`, `onchange_`, `before_`, `after_` and `.tmpl`, with the extension its
content needs:

```text
~/.local/share/kdf/
  directories.txt               # run_onchange_after_directories.sh.tmpl (built)
  dependencies-brew.Brewfile    # run_onchange_after_dependencies-brew.sh.tmpl: tools/* formulas, apps/* casks
  dependencies-apt.txt          # run_onchange_after_dependencies-apt.sh.tmpl: one package per line, sorted
  dependencies-apk.txt
  dependencies-mise.toml
  dependencies-zinit.txt         # not built: no zinit flag yet
```

Built: brew, apt, apk and mise (`apt` and `apk` keep the fixed order of the flags, like
`directories.txt`, not a sorted list; mise's file has `[tools]` and a `## flag:` line above each
tool, as TOML takes no comment after a field in this source).

Example diff after enabling `tools/neovim`:

```diff
--- a/.local/share/kdf/dependencies-brew.Brewfile
+++ b/.local/share/kdf/dependencies-brew.Brewfile
 brew "gh"
 brew "git"
+brew "neovim" # flag: tools/neovim
```

Rules (also in AGENTS.md, "Scripts"):

- **One source of truth.** A shared template (`cdata/<topic>/...`, e.g.
  `cdata/directories/helpers/render`, `cdata/dependencies/render <manager>`) produces the list.
  Both the state file and the script use it, so they can never disagree.
- **Script stays thin.** The script contains only the commands plus a hash of the rendered list
  so `run_onchange_` still triggers:

  ```bash
  ## dependencies hash: {{ includeTemplate "cdata/dependencies/render" (dict "manager" "brew" "context" .) | sha256sum }}
  brew bundle --file="$HOME/.local/share/kdf/dependencies-brew.Brewfile"
  ```

  A script may render its commands from the same template instead of reading the file back when
  that keeps quoting exact (`directories` renders one `mkdir -p` per entry).
- **Ordering.** `run_onchange_before_` scripts run **before** target files are written, so the state
  file does not exist yet on first apply. Decided: the dependency scripts are
  `run_onchange_after_` (packages install after the config files). Nothing written by the apply
  needs a tool at write time (templates are rendered by chezmoi, not by the tools), the brew
  script reads its Brewfile, and a config file in place before its tool is harmless. Order among
  them: see [Tools, apps and packages](#tools-apps-and-packages).
- **Comments show why.** Each line notes its source (`_base`, profile, or `flag: <name>`), which also
  answers "why is this installed here?" (the alpine brew bug would have been visible as
  `brew "neovim" # flag: tools/neovim` in a file that should not exist on alpine).
- **Optional cleanup.** Because the full desired list is a file, removal becomes possible
  (`brew bundle cleanup --file=...`), but keep it opt-in per manager.
- **Skip installers that are not used** on the platform: no file is rendered (see
  [Tools, apps and packages](#tools-apps-and-packages)), so `chezmoi managed` also documents which
  installers a machine uses.

### Directory layout

```text
home/
  .chezmoi.yaml.tmpl       # prompts, saves platform / profile.name / profile.variant
  .chezmoiignore           # host guard; calls validate (disabled flags: abortEmpty)
  .chezmoidata/
    _definitions/
      profiles.yaml        # names, variants, default variant
      featureFlags/<namespace>.yaml
      featureFlags/_example.yaml  # every spec form, commented out (no flag)
    _base.yaml             # _base values
    dynamic/<platform>.yaml  # every <name> and <name>/<variant> of a platform
  .chezmoiscripts/         # run_* scripts, no target: hash of the state file + commands
  dot_local/share/kdf/     # one state file per script (directories.txt.tmpl, dependencies-<installer>.<ext>.tmpl)
  .chezmoitemplates/       # logic only
    cdata/featureFlags/{helpers,internal}/
    cdata/settings/{helpers,internal}/
    cdata/directories/helpers/  # path (one flag), list, render (state file lines)
    cdata/dependencies/{helpers,internal}/  # method, list, <installer> (state file lines)
  .featureFlags/
    <namespace>/<name>/    # content of the flag <namespace>/<name>
```

Data files are block YAML: no flow (JSON) map except the empty `{}`, and a flow list only when it
is short (one line).

### Profiles and variants

A profile has two fields. Both have a default and both can be overridden.

| Field | Meaning | Default | Values |
|---|---|---|---|
| `profile.name` | Where it runs | auto-detected (`global/variables/profile`) | `machine`, `docker`, `actions` |
| `profile.variant` | How much it installs | `_definitions.profiles.<name>.defaultVariant` | `none`, `minimal`, `lite`, `full` |

```yaml
_definitions:
  profiles:
    machine: { defaultVariant: full, variants: [minimal, lite, full] }
    docker:  { defaultVariant: lite, variants: [none, minimal, lite, full] }
    actions: { defaultVariant: lite, variants: [lite, full] }
```

`.chezmoi.yaml.tmpl` asks **only three prompts**, in this order (the variant default depends on the
profile). Prototype: `home/.chezmoi.yaml.tmpl`.

| Prompt | Saved as | Default |
|---|---|---|
| `platform` | `platform` | detected (`darwin`, `linux/<os-release id>`) |
| `profile` | `profile.name` | detected (`GITHUB_ACTIONS`, `DOCKER`, else `machine`) |
| `variant` | `profile.variant` | `_definitions.profiles.<name>.defaultVariant` |

```text
{{- $platform := promptStringOnce $saved (list "platform") "platform" $detectedPlatform -}}
{{- $name := promptStringOnce $saved (list "profile" "name") "profile" $detectedName -}}
{{- $variant := promptStringOnce $saved (list "profile" "variant") "variant" $defaultVariant -}}
```

Behavior (tests 06, 07, 09):

- Interactive: asked once, then saved.
- Non-interactive: `--promptDefaults` takes the detected / default values;
  `--promptString "variant=minimal"` (or `"platform=...,profile=...,variant=..."`) sets them.
- Once saved, `--promptString` alone is ignored; `--prompt --promptString ...` replaces the answer.
- `promptString*`, not `promptChoice*`: `--promptString` does not answer `promptChoice*` (test 09).
  The template validates each value instead and fails with the allowed list. It also fails when
  `_dynamic.<platform>.<name>/<variant>` does not exist.
- A list path (`list "profile" "name"`) saves a nested key in `chezmoi.yaml`.
- The template reads `_definitions` itself (`glob .chezmoi.sourceDir`), because `.chezmoidata` is not
  in `.` during `init` (test 04). On a remote init the repo is already cloned at that point, so this
  also works for `chezmoi init kc-workspace`.

Variants are cumulative (`none ⊂ minimal ⊂ lite ⊂ full`):

| Variant | Adds | Use |
|---|---|---|
| `none` | nothing: dotfiles only, no package installs (flags enabled in `_base`, such as `shell/zsh`, stay on) | shared or borrowed server; "all off" baseline in the CI render matrix |
| `minimal` | usable shell, small installs: `ssh::security:config`, `git::personal:config` (no email), `zinit::plugins:install`, `nvim::cli:install` | IoT, Raspberry Pi, small VM |
| `lite` | heavy installs, no secrets: toolchains (node, go, python, uv), `nvim::plugins:install`, `ai::*:enable`, `aws::enable`, `kube::personal:config` | docker image, PR CI |
| `full` | secrets: age flags (`git/sign`, `ssh/{github,gitlab,bitbucket,homepi}`), and on `machine` the 1Password app flags (`git/onepassword`, `ssh/onepassword`) | own machine, main CI |

Notes:

- Built so far: `nvim::cli:install` is `tools/neovim`; with it `tools/mise` (v1 installed mise on
  every profile, without a flag). Both are on in `_base` and off on docker `none` (no installs),
  so on from `minimal` up.
- Variants depend on the name: `docker/full` has no 1Password app, so the `*::onepassword:config`
  flags only belong in `machine/full`.
- Platform requirements (e.g. `mise::node:unofficial-builds` on alpine, `wd::vscode*:path` on darwin)
  go in `_dynamic.<platform>.<name>`, not in a variant, so a variant means the same on every platform.
- For variants to control installs, every package is a `tools/*`, `apps/*` or `packages/*` flag
  (v1 had loose apt / brew / mise lists in `docker.*.yaml`). The bootstrap prerequisites the apply
  itself needs (zsh, git) are installed before chezmoi runs, not by a flag.
- `--override-data-file` stays for one-off changes only. It is not saved (test 03).

### Commands per scenario

```shell
## 1. Mac machine (machine + darwin detected, variant full)
chezmoi init kc-workspace --apply --force --purge-binary --promptDefaults
## choose everything by hand
chezmoi init kc-workspace --apply --force --purge-binary --prompt

## 2. Linux machine (machine + linux/<distro> detected): same as 1

## 3. IoT / small machine
chezmoi init kc-workspace --apply --force --purge-binary --promptDefaults \
  --promptString "variant=minimal"

## 4. Docker image build (docker detected, variant lite)
chezmoi init --apply --force --purge-binary --promptDefaults

## 5. Upgrade a running container
chezmoi init --apply --prompt --promptString "variant=full"  # saved
chezmoi apply --override-data-file extra.yaml                                        # one run only

## 6. PR on GitHub Actions (actions detected, variant lite); keeps chezmoi for the verify
chezmoi init --apply --force --promptDefaults --source "$GITHUB_WORKSPACE"
chezmoi verify --exclude scripts --source "$GITHUB_WORKSPACE"   # every managed file equals the source

## 7. main branch on GitHub Actions (then the same verify)
chezmoi init --apply --force --promptDefaults --source "$GITHUB_WORKSPACE" \
  --promptString "variant=full"

## Other
chezmoi init --source . --apply --dry-run --verbose   # test a local working copy
chezmoi update --init --apply                         # daily update, keeps saved profile
chezmoi init --prompt                                 # re-answer every prompt
chezmoi purge                                         # uninstall
```

## Proving coverage

The test matrix is `profiles × platforms × flag states`. Full enumeration is too big, so cover it in
layers:

| Level | What | How |
|---|---|---|
| Schema | Every flag in data is defined; `requires` / `conflicts` are consistent; every method in `spec.value.choices` of a `tools/*`, `apps/*` or `packages/*` flag is an installer of some platform | template that renders `_definitions` checks, run in CI |
| Schema | Every variant listed in `_definitions.profiles` exists as `_dynamic.<platform>.<name>/<variant>` on each platform that has `<name>` | template check, run in CI |
| Render | Every supported `<platform>.<name>/<variant>` renders all templates and scripts without error | `chezmoi execute-template` / `chezmoi apply --dry-run` with `--override-data-file` per combination, in CI |
| Flags | Each flag rendered **on** and **off** at least once (pairwise with platforms) | generated override files in CI |
| Apply | Real install on supported pairs | **Built** for actions/ubuntu: jobs `lite` (pull request) and `full` (push) in `.github/workflows/main.yaml` run both test suites, `chezmoi init --apply` on the runner (scenarios 6 and 7), `chezmoi verify` (every managed target byte for byte) and `~/.local/bin/kdf-verify.sh`, which that apply installs. Not built: docker bake for ubuntu, debian, alpine on PR (`push: false`); locally the sandbox covers them |

The supported combinations are exactly the keys under `_dynamic.<platform>`, so the matrix is
generated from data.

Built so far, all run by CI through the two suites: the schema rows that apply to the built model
(`helpers/validate`, the layer check of the config template) and one render of every defined flag for
every `_dynamic` layer combination (`tests/source/05-data-resolves.sh`). The suites run twice in
each job: without the host guard marker (the guard holds on the runner) and, for the source suite,
again after the job created it (the apply path). Not built: the generated on / off matrix per flag.

## Migration plan

The source was restarted empty and is rebuilt one flag at a time; there is no v1 code path to
remove and no v1 `chezmoi.yaml` to convert (a v1 machine runs `chezmoi init` again).

Done:

- `_definitions`, the one merge rule, flags as a map, `cdata/` and `.featureFlags/` layout.
- Profiles and variants (`profile.variant` prompt, every `_dynamic` layer).
- CI: `lite` on a pull request, `full` on a push, real apply, `chezmoi verify`, `kdf-verify.sh`,
  MegaLinter.
- Visible script state (`directories.txt`), flags `shell/zsh`, `vcs/git`, `config/directories`,
  `kamontat/directory`, `smartertravel/directory`.
- Installs, part 1 and 2: flag `spec`, `_definitions.platforms.<platform>.installers`, the
  `tools/*` namespace, one script and state file per installer (brew, apt, apk, mise), flags
  `tools/mise` and `tools/neovim`.

Next, in order:

1. **Installs, the rest**: the `apps/*` and `packages/*` namespaces and the zinit installer, each
   with its first flag ([Tools, apps and packages](#tools-apps-and-packages)). Waiting for them
   (the tools must be installed first): the `vcs/git` follow-ups from v1 `home/dot_gitconfig.tmpl`,
   the `gh auth git-credential` helper for github.com and gist.github.com, and the git-lfs filter.
2. **Secrets**: age and 1Password per variant, fail instead of empty ([Secrets](#secrets)).
3. **Group flags** on top: `kamontat/git`, `kamontat/ssh`, `smartertravel/git`,
   `smartertravel/aws`, ... Owner's answers so far for the identity flags `kamontat/git` and
   `smartertravel/git`: `user.name` only until secrets exist, and independent of `vcs/git`.
4. **The rest of v1** (`docs/data-v1.yaml`): nvim plugins, zinit plugins, ai tools, kube, aws-vpn,
   wd paths.
5. **CI render matrix**: each flag on and off at least once; docker bake for ubuntu, debian, alpine.

## Open questions

- Work flags (v1 `*::stm:*`) are `smartertravel/*` flags. Where are they enabled: in
  `machine/full`, or per machine through `_overrides`? They need secrets and only belong on a work
  machine.
- Unclassified flags: `ai::copilot:enable`; does `kube::personal:config` hold secrets; does
  `git::sign:config` need 1Password?
- Should `docker` and `actions` profiles share a base (both non-interactive)?
- Should the dotfiles handle the global `compinit` of Ubuntu's `/etc/zsh/zshrc`
  (`skip_global_compinit` in a managed `~/.zshenv`)? It runs before `~/.zshrc` and slows the start.
- Decided: install scripts are `run_onchange_after_` (the state file exists first, and nothing
  the apply writes needs a tool at write time; see [Visible script state](#visible-script-state)).
  Revisit when a flag needs a tool while its file is written (a `before_` script with the list
  rendered inline).
