# kc's dotfiles

Personal dotfiles of [kamontat](https://github.com/kamontat), managed with
[chezmoi](https://www.chezmoi.io). v2, built one feature flag at a time; design in
[`docs/REDESIGN.md`](docs/REDESIGN.md).

> **Sandbox-only for now.** A temporary [host guard](#host-guard) blocks every system without the
> sandbox marker, until v2 is ready for real machines.

## Terminology

One meaning per term, in every document. Always the full term: a **dependencies installer**, never
just "installer".

### chezmoi

- **Source directory**: `home/`, the folder chezmoi reads (set by `.chezmoiroot`).
- **Managed target**: a file, folder or script chezmoi manages in the home directory.
- **Init answers**: platform, profile name and profile variant, asked once by `chezmoi init` and
  saved in `~/.config/chezmoi/chezmoi.yaml`.

### Safety

- **Sandbox marker**: the file `/etc/kdf-sandbox`: "this system may be changed".
- **Host guard**: the temporary check that makes chezmoi do nothing without the sandbox marker.
- **Sandbox container**: a docker container from `mise run sandbox:start`, with the sandbox marker.
- **CI runner**: the throwaway GitHub machine of a CI job. It creates the sandbox marker.
- **Release workflow**: `.github/workflows/release.yaml`. Builds and pushes the dotfiles image,
  makes the release (git tag, GitHub release, `CHANGELOG.md`).
- **Publish switch**: `enabled` in the job `prepare` of the release workflow. Off until the host
  guard goes: the release workflow builds but does not push or release.
- **Dotfiles image**: a docker image with this repository applied (profile name `docker`), for
  others to run or build on: `ghcr.io/kc-workspace/dotfiles`, `kamontat/dotfiles`. Not published
  yet. Not a sandbox container image.

### Systems

- **Platform**: the OS: `darwin`, `linux/ubuntu`, `linux/debian`, `linux/alpine`.
- **Profile name**: the kind of system: `machine`, `docker` or `actions` (GitHub Actions).
- **Profile variant**: how much a profile name gets: `none`, `minimal`, `lite` or `full`.
- **Profile**: `<profile name>/<profile variant>` (`docker/lite`).

### Data

- **Data layer**: one place that sets feature flags and settings. Later wins: flag spec
  defaults < `_base` < `_dynamic.<platform>.<profile name>` < `_dynamic.<platform>.<profile>` <
  `_overrides`.
- **Feature flag**: one optional behavior, named `<namespace>/<name>` (`shell/zsh`).
- **Flag definition**: a feature flag's entry in `_definitions.featureFlags`: description,
  `requires`, flag spec.
- **Flag value**: the main field of a feature flag (`value`).
- **Enabled flag**: flag value not `false`, `0` or `""`. Otherwise a **disabled flag**.
- **Flag setting**: an extra field of a feature flag, under `settings` (`history.size`).
- **Setting name**: the key of a flag setting, 1 to 3 parts joined by a dot, the same in the flag
  spec, every data layer and the helpers.
- **Setting group**: the parts before the last of a setting name (`history` for `history.size`
  and `history.shared`). Not a flag setting itself.
- **Flag spec**: type, default and allowed values (`choices`) of the flag value and each flag
  setting (`spec`).
- **Flag content**: the files in `home/.featureFlags/<namespace>/<name>/`.
- **Flag verify file**: `home/.featureFlags/<namespace>/<name>/_verify.tmpl`, the checks
  `kdf-verify.sh` runs for one feature flag. The leading `_` marks a reserved name, not flag
  content.

### Installs

- **Install flag**: a `tools/*` feature flag (later `apps/*`, `packages/*`) that installs one
  package.
- **Dependencies installer**: a tool that installs packages: `brew`, `apt`, `apk`, `mise`, `zinit`.
- **System dependencies installer**: the platform's own one: `brew` (darwin), `apt` (ubuntu,
  debian), `apk` (alpine).
- **Install method**: the flag value of an install flag: `true` (the platform's first dependencies
  installer) or a dependencies installer name.
- **Dependencies script**: `run_onchange_after_dependencies-<dependencies installer>.sh`, the
  chezmoi script of one dependencies installer.

### Project folders

- **Project root**: the folder under `$HOME` holding the project folders (flag setting `root` of
  `config/directories`, `Projects`).
- **Project folder**: `~/<project root>/<name>`, created by a project folder flag.
- **Project folder flag**: a `<group>/directory` feature flag (`kamontat/directory`).
- **Directories script**: `run_onchange_after_directories.sh`, creates the project folders.

### Scripts and commands

- **Chezmoi script**: a `run_*` script in `home/.chezmoiscripts/`.
- **Script state file**: the file under `~/.local/share/kdf/` recording what one chezmoi script was
  given (`directories.txt`, `dependencies-apk.txt`).
- **kdf command**: a `kdf-*` command in `~/.local/bin` (`kdf-verify.sh`).

### Templates and tests

- **Template helper**: a template in `home/.chezmoitemplates/cdata/*/helpers/`, the only way
  templates read feature flags and settings.
- **Internal template**: a template in `home/.chezmoitemplates/cdata/*/internal/`, the only kind
  that reads data layers directly.
- **Behavior suite**: `tests/chezmoi/`, the chezmoi behavior this repository relies on.
- **Source suite**: `tests/source/`, the checks on the source directory.
- **Apply path**: the part of the source suite that runs only with the sandbox marker.

## Usage

A sandbox container needs [mise](https://mise.jdx.dev) and [docker](https://www.docker.com). A
real install needs git and zsh (and Homebrew on macOS) first.

### Sandbox container

From the repository root. Host edits sync into the sandbox container within a second.

```shell
mise run sandbox:start alpine --apply   # init + apply, then a shell in the sandbox container
mise run sandbox:stop alpine            # throw it away (no target: every sandbox)
```

Distro: `ubuntu` (default), `debian` or `alpine`. Profile name: `docker` (default), `machine` or
`actions`. More options: [`docs/SANDBOX.md`](docs/SANDBOX.md).

### Machine

Blocked by the host guard for now. Afterwards, on a Mac or Linux machine:

```shell
chezmoi init kc-workspace --apply --force --purge-binary --promptDefaults
chezmoi init kc-workspace --apply --force --purge-binary --prompt   # choose every init answer
chezmoi update --init --apply                                       # daily update
```

### Dotfiles image

Not published yet: the release workflow builds it on every pull request but pushes nothing until
the host guard goes ([CONTRIBUTING, release workflow](CONTRIBUTING.md#release-workflow)).

Once published: user `kamontat`, zsh as login shell, chezmoi, this repository applied with
profile name `docker`, for `linux/amd64` and `linux/arm64`, in two registries:

- GitHub Container Registry: `ghcr.io/kc-workspace/dotfiles`
- Docker Hub: `kamontat/dotfiles`

A release runs every Monday (or by hand) from `main`. Tags: the
[docker/metadata-action](https://github.com/docker/metadata-action#tags-input) defaults plus the
version, each with the distro (`ubuntu`, `debian`, `alpine`) as suffix:

- `latest-<distro>`: the newest release.
- `<YYYY.M.MICRO>-<distro>`: one release, the git tag without `v` (`2026.12.3-ubuntu`).
- `main-<distro>`: the release from `main`.
- `nightly-<distro>`: the weekly release (the action's name for a scheduled build).

Run it (examples use `ghcr.io` and `latest-ubuntu`; the rest work the same):

```shell
docker pull ghcr.io/kc-workspace/dotfiles:latest-ubuntu
docker run --rm -it ghcr.io/kc-workspace/dotfiles:latest-ubuntu
docker run --rm -it -v "$PWD:/home/kamontat/work" -w /home/kamontat/work ghcr.io/kc-workspace/dotfiles:latest-ubuntu
```

Build on it:

```dockerfile
FROM ghcr.io/kc-workspace/dotfiles:latest-ubuntu
RUN chezmoi init --apply --prompt --promptString "variant=full"
```

Inside a container, change the profile variant or pull the latest dotfiles:

```shell
chezmoi init --apply --prompt --promptString "variant=full"
chezmoi update --init --apply
kdf-verify.sh
```

Profile variants: `none` installs and creates nothing; `minimal` keeps the personal project folder
only; `lite` is the default; `full` adds everything profile name `docker` allows.

### GitHub Actions

`GITHUB_ACTIONS=true` selects profile name `actions`. CI applies this repository on its CI runner:
`actions/lite` on a pull request, `actions/full` on a push ([CONTRIBUTING, CI](CONTRIBUTING.md#ci)).

### Choose the init answers

`chezmoi init` asks once and saves:

1. `platform`: detected from the OS.
2. `profile`: `actions` with `GITHUB_ACTIONS=true`, `docker` with `DOCKER=true`, else `machine`.
3. `variant`: `full` for `machine`, `lite` for `docker` and `actions`.

```shell
chezmoi init --promptDefaults                                   # defaults, no prompts
chezmoi init --promptDefaults --promptString "variant=minimal"  # set one init answer
chezmoi init --prompt --promptString "variant=lite"             # change a saved init answer
```

### Change a feature flag for one run

```shell
chezmoi apply --override-data '{"_overrides":{"featureFlags":{"shell/zsh":{"settings":{"keymap":"vi"}}}}}'
```

### Check the applied home

```shell
kdf-verify.sh                                         # in ~/.local/bin
KDF_VERIFY_EXPECT_PROFILE_VARIANT=lite kdf-verify.sh  # also check a saved init answer
```

What it checks: [kdf-verify.sh](#kdf-verifysh).

## Features

### Built-in features

On every system, no feature flag needed.

#### Profiles

One source directory for every system: the init answers pick the data layers, the data layers set
the feature flags. Profile variants per profile name:

- `machine`: `minimal`, `lite`, `full` (default).
- `docker`: `none`, `minimal`, `lite` (default), `full`.
- `actions`: `lite` (default), `full`.

`none` disables project folders and install flags. `minimal` keeps only the personal project
folder (linux `machine` and `docker`).

#### Data layers

Feature flags and settings resolve through the [data layers](#data): maps merge per key, scalars
and lists are replaced, and a later data layer replaces a flag setting as a whole, maps too.
Inside one data layer (`_overrides` in `chezmoi.yaml` plus `--override-data`) chezmoi merges maps
first. A misspelled feature flag, a wrong type or a value outside the flag spec fails the render,
naming the feature flag and data layer, before `apply`, `diff` or `status` writes anything.

#### Host guard

Temporary. Without the sandbox marker, `chezmoi init` fails and every managed target is ignored:
`apply`, `diff`, `status` and `managed` see nothing. Only the sandbox container image and the CI
runner create the sandbox marker, and both are thrown away.

#### kdf-verify.sh

A kdf command installed by every apply. Checks the applied home in four parts:

1. Information: platform, profile, host, user, chezmoi.
2. Expected data: the saved init answers, against each `KDF_VERIFY_EXPECT_PLATFORM`,
   `KDF_VERIFY_EXPECT_PROFILE_NAME`, `KDF_VERIFY_EXPECT_PROFILE_VARIANT` that is set.
3. Feature flags: the checks of each enabled flag's flag verify file; a note for a disabled one.
4. Summary: exit `0` verified, `1` a check failed, `2` bad usage or no sandbox marker.

Report helpers: `~/.local/bin/.kdf-utils/`, shared with later kdf commands.

#### Script state files

Each chezmoi script records its data in a script state file under `~/.local/share/kdf/`
(`directories.txt`, `dependencies-<dependencies installer>.<ext>`), so `chezmoi diff` shows a real
`+`/`-` diff. Comments are aligned; each chezmoi script logs its steps as `[kdf <script>] ...`.

#### Dependencies scripts

One per dependencies installer, the system dependencies installer first, then `mise`. Installs
only what is missing, never upgrades or removes; uses `sudo` unless root.

### Feature flags

Per feature flag: what it does, where it is enabled, its flag settings.

#### shell/zsh

Core zsh config: `~/.zshrc` with env, `PATH`, history, aliases, key bindings, completion and
terminal title. No plugins. Runs `mise activate zsh` while `tools/mise` is enabled. Enabled on
every profile.

Aliases: those of the setting `aliases` (default `c` for `clear`, `e` for `exit`); `m` (`mise`)
and `mr` (`mise task run`) while `tools/mise` is enabled and mise is found; `v` (`nvim`) while
`tools/neovim` is enabled.

Flag settings:

- `aliases`: alias name to command (default `c: clear`, `e: exit`), in name order. The command is
  written as given, in single quotes; an empty command adds nothing.
  These names fail the render:
  - an empty name, or one with `=`, a quote (`'`, `"`), a backtick, a backslash, whitespace
    (Unicode too, such as U+00A0), or a control or invisible (format) character;
  - a dot: a map key cannot have one (flag setting rule), so `..` cannot be an alias;
  - a zsh reserved word (`!`, `[[`, `{`, `}`, `case`, `coproc`, `declare`, `do`, `done`, `elif`,
    `else`, `end`, `esac`, `export`, `fi`, `float`, `for`, `foreach`, `function`, `if`,
    `integer`, `local`, `nocorrect`, `readonly`, `repeat`, `select`, `then`, `time`, `typeset`,
    `until`, `while`) or `[`: it would break the lines of `~/.zshrc` after it.

  The tool aliases come later in `~/.zshrc`, so they win over a name of theirs: `m`, `mr` while
  `tools/mise` is enabled and mise is found, `v` while `tools/neovim` is enabled.
  A data layer that sets `aliases` replaces the whole map, the default included, so it repeats `c`
  and `e` to keep them; inside one data layer the maps merge. Keep `c`, `e` and add `ll`:

  ```yaml
  _base:
    featureFlags:
      shell/zsh:
        settings:
          aliases:
            c: clear
            e: exit
            ll: ls -l
  ```

  Drop `e`: leave it out, or set it to `""`:

  ```yaml
  _base:
    featureFlags:
      shell/zsh:
        settings:
          aliases:
            c: clear
            e: ""
  ```

  An alias applies to the lines of `~/.zshrc` after it too, so a name that one of them runs
  (`unset`, `eval`) changes what it does.
- `debug.trace`: `set -x` first in `~/.zshrc`: `none`, `comment` (default, commented out) or
  `enable`.
- `debug.profile`: `zmodload zsh/zprof` first and `zprof` last: `none`, `comment` (default) or
  `enable`. With either on `enable`, `kdf-verify.sh` skips the checks that run zsh.
- `keymap`: `auto` (default, zsh decides), `emacs` or `vi`.
- `history.shared`: share history between running shells (default `true`).
- `history.size`: lines kept (default `1000`).
- `paths`: extra `PATH` entries, first wins (default none).
- `title.mode`: `path` (default) shows the current path; `none` leaves the title alone.
- `title.pathPrefixes`: `"<label>:<directory>"` title labels (default `[TMP]` for `/tmp` and
  `$TMPDIR`).

#### vcs/git

Plain git config: `~/.gitconfig` with core, init, log, blame, colors, aliases, push, pull, column,
rerere and branch settings. No identity, signing, credentials, git-lfs or `includeIf`. Enabled on
every profile.

Flag settings:

- `editor`: `core.editor` (default `vim`).
- `defaultBranch`: `init.defaultBranch` (default `main`).

#### config/directories

The project root of the project folder flags; creates nothing itself. Enabled on every profile
except `docker/none`.

Flag settings:

- `root`: the project root under `$HOME` (default `Projects`).

#### kamontat/directory

Personal project folder flag: creates `~/Projects/Personal` (never removes it) and adds the `[PS]`
title prefix. Enabled on every profile except `docker/none`.

Flag settings:

- `name`: the folder under the project root (default `Personal`).
- `shortName`: the title prefix id (default `ps`).

#### smartertravel/directory

Work project folder flag: creates `~/Projects/Smartertravel` (never removes it) and adds the `[ST]`
title prefix. Disabled on profile variant `minimal` (linux `machine`, `docker`) and on
`docker/none`.

Flag settings:

- `name`: the folder under the project root (default `Smartertravel`).
- `shortName`: the title prefix id (default `st`).

#### tools/mise

Install flag for [mise](https://mise.jdx.dev), the tool version manager. Also the `mise`
dependencies installer of other install flags. Enabled on every profile except `docker/none`.

Install methods: `true`, `brew` (darwin), `apt` (ubuntu, debian, through `extrepo`) or `apk`
(alpine). No flag settings. With `shell/zsh`: `mise activate zsh` and the aliases `m`, `mr` in
`~/.zshrc`.

#### tools/neovim

Install flag for [Neovim](https://neovim.io) (`nvim`). Enabled on every profile except
`docker/none`.

Install methods: `true`, `brew`, `apt`, `apk` or `mise` (not on alpine). No flag settings. With
`shell/zsh`: the alias `v` in `~/.zshrc`.

#### Not built yet

`apps/*` and `packages/*` install flags, the `zinit` dependencies installer, flag `conflicts`,
secrets.

## Known issues

### Project folder deleted by hand is not created again

The directories script is `run_onchange_`: a plain `apply` does not rerun it, and `kdf-verify.sh`
reports the project folder as failed.

Workaround: forget the chezmoi script's state, then apply.

```shell
chezmoi state delete --bucket=entryState --key="$HOME/.chezmoiscripts/directories.sh" && chezmoi apply
chezmoi state delete-bucket --bucket=entryState   # every run_onchange_ chezmoi script
```

Reference: <https://www.chezmoi.io/user-guide/use-scripts-to-perform-actions/>

### Disabling a feature flag removes its files, also ones you wrote

A disabled flag's managed target renders empty (`abortEmpty`), so `apply` removes the file, even
one chezmoi did not write: `~/.zshrc` with `shell/zsh` off, `~/.gitconfig` with no flag writing
it, the script state file of an unused dependencies installer. Folders stay (project folders).

Workaround: run `chezmoi diff` first (a removed file shows as `deleted file`) and copy what you
want to keep.

Reference: <https://www.chezmoi.io/reference/templates/functions/abortEmpty/>

### Unused dependencies installer uninstalls nothing

When no enabled flag uses a dependencies installer, its packages stay installed and `apply`
removes its script state file, the last record of them.

Workaround: before the `apply`, read the script state file (or its `-` lines in `chezmoi diff`),
then remove each package.

```shell
mise unuse -g <tool>            # or: mise uninstall <tool>
sudo apt-get remove <package>
sudo apk del <package>
brew uninstall <formula>
```

Reference: [CONTRIBUTING, installs](CONTRIBUTING.md#installs)

### Comment alignment widens a script state file diff

Script state files pad entries so the comments align. Removing the longest entry re-pads the
others, so `chezmoi diff` shows them changed too.

Workaround: none needed; compare the names, not the spaces.

Reference: [Script state files](#script-state-files)

### chezmoi diff shows a changed chezmoi script as a whole new file

chezmoi does not diff a `run_onchange_` chezmoi script against what last ran.

Workaround: read the diff of its script state file under `~/.local/share/kdf/`.

Reference: [`tests/chezmoi/README.md`](tests/chezmoi/README.md) (test 13)

### Host guard gaps

- `chezmoi update` still pulls the repository.
- Templates of `.chezmoiexternal.*` and `.chezmoiremove` still run; each must check the sandbox
  marker itself.
- With an existing config, `status` and `diff` print "config file template has changed, run
  chezmoi init"; that `init` fails on the host guard and keeps the config.

Workaround: none needed while the host guard is temporary.

Reference: [Host guard](#host-guard)

### Dotfiles image not published

The dotfiles image cannot apply this repository while the host guard exists, so the publish switch
is off.

Workaround: use a sandbox container.

Reference: [CONTRIBUTING, release workflow](CONTRIBUTING.md#release-workflow)

### A misspelled init answer key is ignored

`--promptString "varient=full"` applies the default profile variant, no error.

Workaround: run `kdf-verify.sh` with the `KDF_VERIFY_EXPECT_*` variables.

Reference: <https://www.chezmoi.io/reference/commands/init/>

### The strings "false" and "0" make an enabled flag

Only `false`, `0` and `""` disable a flag; the strings `"false"` and `"0"` count as enabled.

Workaround: write the flag value unquoted.

Reference: [CONTRIBUTING, feature flags](CONTRIBUTING.md#feature-flags)

### tools/neovim with install method mise fails on alpine

mise has no musl build of neovim.

Workaround: install method `true` or `apk`.

Reference: <https://github.com/neovim/neovim/releases>

### tools/mise on debian and ubuntu needs extrepo

mise is not in the Debian or Ubuntu archive; it needs Debian 11+ or Ubuntu 22.04+.

Workaround: none needed; the `apt` dependencies script enables the mise repository with
`extrepo`.

Reference: <https://mise.jdx.dev/installing-mise.html>

### mise tools only in interactive zsh

`~/.zshrc` uses `mise activate`, not shims: scripts do not see mise tools.

Workaround: in scripts, `mise exec -- <tool>`.

Reference: <https://mise.jdx.dev/dev-tools/shims.html>

### MISE_DATA_DIR or MISE_CONFIG_DIR makes kdf-verify fail

The mise dependencies script and the `tools/neovim` check of `kdf-verify.sh` run mise with the
XDG directories of `~/.zshrc` (`~/.config/mise`, `~/.local/share/mise`). A `MISE_DATA_DIR` or
`MISE_CONFIG_DIR` set elsewhere moves mise away from them, and `kdf-verify.sh` can report a tool
that mise installed as missing.

Workaround: leave both unset, or set them to `~/.local/share/mise` and `~/.config/mise`.

Reference: <https://mise.jdx.dev/configuration.html>

### compinit aborts on the CI runner

The GitHub Ubuntu image has a world-writable `/usr/share/zsh`.

Workaround: `sudo chmod -R go-w /usr/share/zsh` (the CI jobs do this).

Reference: <https://zsh.sourceforge.io/Doc/Release/Completion-System.html>

### macOS cannot run in a sandbox container

A sandbox container is Linux: no macOS, systemd, GUI or 1Password app.

Workaround: a macOS VM, such as [tart](https://tart.run) on Apple Silicon.

Reference: [`docs/SANDBOX.md`](docs/SANDBOX.md#limits)

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).
