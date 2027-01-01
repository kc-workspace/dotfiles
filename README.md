# kc's dotfiles

Personal dotfiles of [kamontat](https://github.com/kamontat), managed with
[chezmoi](https://www.chezmoi.io). This is v2, built one feature flag at a time; the design is in
[`docs/REDESIGN.md`](docs/REDESIGN.md).

> **Sandbox-only for now.** A temporary [host guard](#host-guard) stops this repository on any
> system without the sandbox marker. It goes away once v2 is ready for real machines.

## Terminology

Each term below means one thing in every document of this repository. The docs use the full term,
not a shorter word (a **dependencies installer**, never just "installer").

### chezmoi

- **Source directory**: `home/`, the folder chezmoi reads (set by `.chezmoiroot`).
- **Managed target**: a file, folder or script chezmoi manages in the home directory.
- **Init answers**: the platform, profile name and profile variant `chezmoi init` asks once and
  saves in `~/.config/chezmoi/chezmoi.yaml`.

### Safety

- **Sandbox marker**: the file `/etc/kdf-sandbox`. It says "this system may be changed".
- **Host guard**: the temporary check that makes chezmoi do nothing without the sandbox marker.
- **Sandbox container**: a docker container started by `mise run sandbox:start`. It has the
  sandbox marker.
- **CI runner**: the throwaway GitHub machine of a CI job. It creates the sandbox marker.
- **Release workflow**: `.github/workflows/release.yaml`. Builds the dotfiles image, pushes it and
  makes the release (git tag, GitHub release, `CHANGELOG.md`).
- **Publish switch**: `enabled` in the job `prepare` of the release workflow. Off until the host
  guard is removed: the release workflow then builds without pushing or releasing.
- **Dotfiles image**: a docker image with this repository applied (profile name `docker`), pushed
  to `ghcr.io/kc-workspace/dotfiles` and `kamontat/dotfiles` for others to run or build on. Not
  published yet. Not a sandbox container image.

### Systems

- **Platform**: the OS: `darwin`, `linux/ubuntu`, `linux/debian`, `linux/alpine`.
- **Profile name**: the kind of system: `machine`, `docker` or `actions` (GitHub Actions).
- **Profile variant**: how much a profile name gets: `none`, `minimal`, `lite` or `full`.
- **Profile**: a profile name with a profile variant, written `<profile name>/<profile variant>`
  (`docker/lite`).

### Data

- **Data layer**: one place that sets feature flags and settings. Later wins: flag spec
  defaults < `_base` < `_dynamic.<platform>.<profile name>` < `_dynamic.<platform>.<profile>` <
  `_overrides`.
- **Feature flag**: one optional behavior, named `<namespace>/<name>` (`shell/zsh`).
- **Flag definition**: a feature flag's entry in `_definitions.featureFlags`: description,
  `requires` and flag spec.
- **Flag value**: the main field of a feature flag (`value`).
- **Enabled flag**: a feature flag whose flag value is not `false`, `0` or `""`. Otherwise a
  **disabled flag**.
- **Flag setting**: one extra field of a feature flag (`history.size`), under `settings`.
- **Setting name**: the key of a flag setting, 1 to 3 parts joined by a dot (`history.size`), the
  same in the flag spec, every data layer and the helpers.
- **Setting group**: the flag settings whose setting names share the parts before the last
  (`history` for `history.size` and `history.shared`). Not a flag setting itself.
- **Flag spec**: the type, default and allowed values (`choices`) of the flag value and of each
  flag setting (`spec`).
- **Flag content**: the files of a feature flag in `home/.featureFlags/<namespace>/<name>/`.
- **Flag verify file**: `home/.featureFlags/<namespace>/<name>/_verify.tmpl`, the checks of one
  feature flag that `kdf-verify.sh` runs. The leading `_` marks a reserved name: not flag content.

### Installs

- **Install flag**: a `tools/*` feature flag (later also `apps/*`, `packages/*`). It installs one
  package.
- **Dependencies installer**: a tool that installs packages: `brew`, `apt`, `apk`, `mise` or
  `zinit`.
- **System dependencies installer**: the platform's own dependencies installer: `brew` (darwin),
  `apt` (ubuntu, debian) or `apk` (alpine).
- **Install method**: the flag value of an install flag: `true` (the first dependencies installer
  the platform has) or the name of one dependencies installer.
- **Dependencies script**: `run_onchange_after_dependencies-<dependencies installer>.sh`, the
  chezmoi script of one dependencies installer.

### Project folders

- **Project root**: the folder under `$HOME` that holds the project folders (flag setting `root`
  of `config/directories`, `Projects`).
- **Project folder**: `~/<project root>/<name>`, created by a project folder flag.
- **Project folder flag**: a `<group>/directory` feature flag (`kamontat/directory`).
- **Directories script**: `run_onchange_after_directories.sh`, the chezmoi script that creates
  the project folders.

### Scripts and commands

- **Chezmoi script**: a `run_*` script in `home/.chezmoiscripts/`.
- **Script state file**: the file under `~/.local/share/kdf/` that records what one chezmoi script
  was given (`directories.txt`, `dependencies-apk.txt`).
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

You need [mise](https://mise.jdx.dev) and [docker](https://www.docker.com) to run a sandbox
container. A real install needs git and zsh (and Homebrew on macOS) before chezmoi runs.

### Sandbox container

Try this repository in a throwaway sandbox container, from the repository root. Edits on the host
sync into the sandbox container within a second.

```shell
mise run sandbox:start alpine --apply   # init + apply, then a shell in the sandbox container
mise run sandbox:stop                   # throw it away
```

The distro is `ubuntu` (default), `debian` or `alpine`; the profile name is `docker` (default),
`machine` or `actions`. Init only, raw start and other options are in
[`docs/SANDBOX.md`](docs/SANDBOX.md).

### Machine

Blocked by the host guard for now. Once it is lifted, a Mac or Linux machine installs with:

```shell
chezmoi init kc-workspace --apply --force --purge-binary --promptDefaults
chezmoi init kc-workspace --apply --force --purge-binary --prompt   # choose every init answer
chezmoi update --init --apply                                       # daily update
```

### Dotfiles image

Not published yet. The release workflow builds the dotfiles image on every pull request, but
pushes nothing until the host guard is removed (see
[CONTRIBUTING, release workflow](CONTRIBUTING.md#release-workflow)). Once published, the dotfiles
image has user `kamontat` with zsh as the login shell, chezmoi, and this repository applied with
profile name `docker`, for `linux/amd64` and `linux/arm64`. The same image goes to two
registries:

- GitHub Container Registry: `ghcr.io/kc-workspace/dotfiles`
- Docker Hub: `kamontat/dotfiles`

A release runs every Monday (and by hand) from `main`. Its tags are the default tags of
[docker/metadata-action](https://github.com/docker/metadata-action#tags-input) plus the release
version, with the distro (`ubuntu`, `debian` or `alpine`) as suffix on every tag, `latest`
included:

- `latest-<distro>`: the newest release.
- `<YYYY.M.MICRO>-<distro>`: one release, its version without the `v` of the git tag
  (`2026.12.3-ubuntu` for `v2026.12.3`).
- `main-<distro>`: the release from the branch `main`.
- `nightly-<distro>`: the weekly release (the action's default name for a scheduled build).

The examples use GitHub Container Registry and `latest-ubuntu`; `kamontat/dotfiles` and the other
tags work the same.

Run it for a shell with the dotfiles ready:

```shell
docker pull ghcr.io/kc-workspace/dotfiles:latest-ubuntu
docker run --rm -it ghcr.io/kc-workspace/dotfiles:latest-ubuntu
docker run --rm -it -v "$PWD:/home/kamontat/work" -w /home/kamontat/work ghcr.io/kc-workspace/dotfiles:latest-ubuntu
```

Or build on top of it:

```dockerfile
FROM ghcr.io/kc-workspace/dotfiles:latest-ubuntu
RUN chezmoi init --apply --prompt --promptString "variant=full"
```

Inside a running container, change the profile variant (saved in the init answers) or pull the
latest dotfiles:

```shell
chezmoi init --apply --prompt --promptString "variant=full"
chezmoi update --init --apply
kdf-verify.sh
```

Profile variant `none` installs and creates nothing; `minimal` keeps the personal project folder
only; `lite` is the default; `full` adds everything the profile name `docker` allows.

### GitHub Actions

A job gets the profile name `actions` from `GITHUB_ACTIONS=true`. CI applies this repository on
its CI runner: profile `actions/lite` on a pull request, `actions/full` on a push (see
[CONTRIBUTING, CI](CONTRIBUTING.md#ci)).

### Choose the init answers

`chezmoi init` asks three questions once and saves the init answers:

1. `platform`: detected from the OS.
2. `profile`: the profile name, `actions` with `GITHUB_ACTIONS=true`, `docker` with
   `DOCKER=true`, else `machine`.
3. `variant`: the profile variant, `full` for `machine`, `lite` for `docker` and `actions`.

```shell
chezmoi init --promptDefaults                                   # take the defaults, no prompts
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

See [kdf-verify.sh](#kdf-verifysh) for what it checks.

## Features

### Built-in features

These work on every system, without a feature flag.

#### Profiles

One source directory serves every system. The init answers pick the data layers, and the data
layers enable or disable feature flags. Each profile name has its own profile variants:

- `machine`: `minimal`, `lite`, `full` (default).
- `docker`: `none`, `minimal`, `lite` (default), `full`.
- `actions`: `lite` (default), `full`.

Profile variant `none` disables project folders and install flags. Profile variant `minimal`
keeps only the personal project folder (linux `machine` and `docker`).

#### Data layers

Feature flags and settings resolve through the [data layers](#data): maps merge per key, scalars
and lists are replaced; a later data layer replaces a flag setting as a whole, a map too (inside
one data layer, such as `_overrides` in `chezmoi.yaml` plus `--override-data`, chezmoi merges maps
first). A misspelled feature flag, a wrong type or a value outside its flag spec fails the render
with the feature flag and the data layer, so `apply`, `diff` and `status` stop before writing
anything.

#### Host guard

Temporary, until v2 is ready for real machines. Without the sandbox marker, `chezmoi init` fails
and every managed target is ignored, so `apply`, `diff`, `status` and `managed` see nothing. Only
the sandbox container image and the CI runner create the sandbox marker, both thrown away.

#### kdf-verify.sh

A kdf command installed by every apply. Checks the applied home and prints four parts:

1. Information: platform, profile, host, user, chezmoi.
2. Expected data: the saved init answers, and each `KDF_VERIFY_EXPECT_PLATFORM`,
   `KDF_VERIFY_EXPECT_PROFILE_NAME`, `KDF_VERIFY_EXPECT_PROFILE_VARIANT` that is set.
3. Feature flags: every feature flag, with the checks of its flag verify file when it is enabled,
   or a note when it is disabled.
4. Summary: exit `0` verified, `1` a check failed, `2` bad usage or no sandbox marker.

Its report helpers live in `~/.local/bin/.kdf-utils/`, shared with later kdf commands.

#### Script state files

Each chezmoi script records what it was given in its script state file under
`~/.local/share/kdf/` (`directories.txt`, `dependencies-<dependencies installer>.<ext>`), so
`chezmoi diff` shows a real `+`/`-` diff when it changes.

#### Dependencies scripts

One dependencies script per dependencies installer, run in order: the system dependencies
installer first, then `mise`. A dependencies script installs only what is missing, never upgrades
or removes, and uses `sudo` unless already root.

### Feature flags

Each feature flag lists what it does, where it is enabled by default, and its flag settings.

#### shell/zsh

Core zsh config: writes `~/.zshrc` with env, `PATH`, history, aliases, key bindings, completion
and the terminal title. No plugin manager or plugins. Runs `mise activate zsh` while `tools/mise`
is enabled. Enabled on every profile.

Flag settings:

- `debug.trace`: `set -x` at the top of `~/.zshrc`: `none` (no line), `comment` (default, the
  line commented out) or `enable`.
- `debug.profile`: `zmodload zsh/zprof` at the top and `zprof` at the end of `~/.zshrc`: `none`,
  `comment` (default) or `enable`. With either one `enable`, `kdf-verify.sh` skips the checks
  that run zsh. Each choice of both carries its lines in the flag spec (map `choices`).
- `keymap`: `auto` (default, zsh decides), `emacs` or `vi`.
- `history.shared`: share history between running shells (default `true`).
- `history.size`: lines kept (default `1000`).
- `paths`: extra `PATH` entries, first wins (default empty).
- `title.mode`: `path` (default) shows the current path; `none` leaves the title alone.
- `title.pathPrefixes`: `"<label>:<directory>"` labels in the title (default `[TMP]` for `/tmp`
  and `$TMPDIR`).

#### vcs/git

Plain git config: writes `~/.gitconfig` with core, init, log, blame, colors, aliases, push, pull,
column, rerere and branch settings. No identity, signing, credentials, git-lfs or `includeIf`.
Enabled on every profile.

Flag settings:

- `editor`: `core.editor` (default `vim`).
- `defaultBranch`: `init.defaultBranch` (default `main`).

#### config/directories

Holds the project root of the project folder flags; creates nothing alone. Enabled on every
profile except `docker/none`.

Flag settings:

- `root`: the project root, a folder under `$HOME` (default `Projects`).

#### kamontat/directory

Personal project folder flag: creates the project folder `~/Projects/Personal` on apply, never
removes it, and adds the `[PS]` terminal title prefix. Enabled on every profile except
`docker/none`.

Flag settings:

- `name`: the project folder under the project root (default `Personal`).
- `shortName`: the title prefix id (default `ps`).

#### smartertravel/directory

Work project folder flag: creates the project folder `~/Projects/Smartertravel` on apply, never
removes it, and adds the `[ST]` terminal title prefix. Disabled on profile variant `minimal`
(linux `machine`, `docker`) and on `docker/none`.

Flag settings:

- `name`: the project folder under the project root (default `Smartertravel`).
- `shortName`: the title prefix id (default `st`).

#### tools/mise

Install flag for [mise](https://mise.jdx.dev), the tool version manager; it also provides the
`mise` dependencies installer for other install flags. Enabled on every profile except
`docker/none`.

Install methods: `true`, `brew` (darwin), `apt` (ubuntu, debian, through `extrepo`) or `apk`
(alpine). No flag settings.

#### tools/neovim

Install flag for [Neovim](https://neovim.io) (`nvim`). Enabled on every profile except
`docker/none`.

Install methods: `true`, `brew`, `apt`, `apk` or `mise` (not on alpine). No flag settings.

#### Not built yet

`apps/*` and `packages/*` install flags, the `zinit` dependencies installer, flag `conflicts` and
secrets.

## Known issues

### Project folder deleted by hand is not created again

The directories script is `run_onchange_`, so a plain `apply` does not run it again;
`kdf-verify.sh` reports the project folder as failed.

Workaround: forget the chezmoi script's state, then apply.

```shell
chezmoi state delete --bucket=entryState --key="$HOME/.chezmoiscripts/directories.sh" && chezmoi apply
chezmoi state delete-bucket --bucket=entryState   # every run_onchange_ chezmoi script
```

Reference: <https://www.chezmoi.io/user-guide/use-scripts-to-perform-actions/>

### Disabling a feature flag removes its files, also ones you wrote

A disabled flag's managed target renders empty (`abortEmpty`), so `apply` removes the file:
`~/.zshrc` while `shell/zsh` is disabled, `~/.gitconfig` while no flag that writes it is enabled,
and the script state file of an unused dependencies installer. chezmoi removes the file even when
it did not write it. Folders stay (the project folders of the `<group>/directory` flags).

Workaround: run `chezmoi diff` before `apply` (a removed file shows as `deleted file`), and copy
a file you want to keep first.

Reference: <https://www.chezmoi.io/reference/templates/functions/abortEmpty/>

### Unused dependencies installer uninstalls nothing

When no enabled flag uses a dependencies installer any more, its packages stay installed, and
`apply` removes its script state file (`abortEmpty`), the last record of them.

Workaround: before the `apply`, read the script state file (or the `-` lines `chezmoi diff` shows
for it), then remove each package it lists.

```shell
mise unuse -g <tool>            # or: mise uninstall <tool>
sudo apt-get remove <package>
sudo apk del <package>
brew uninstall <formula>
```

Reference: [CONTRIBUTING, installs](CONTRIBUTING.md#installs)

### chezmoi diff shows a changed chezmoi script as a whole new file

chezmoi does not diff a `run_onchange_` chezmoi script against what last ran.

Workaround: read the diff of its script state file under `~/.local/share/kdf/`.

Reference: [`tests/chezmoi/README.md`](tests/chezmoi/README.md) (test 13)

### Host guard gaps

The host guard does not cover everything:

- `chezmoi update` still pulls the repository.
- Templates of `.chezmoiexternal.*` and `.chezmoiremove` still run; such a template must check
  the sandbox marker itself.
- With an existing config, `status` and `diff` print "config file template has changed, run
  chezmoi init"; that `init` fails on the host guard and keeps the config.

Workaround: none needed while the host guard is temporary.

Reference: [Host guard](#host-guard)

### Dotfiles image not published

The dotfiles image cannot apply this repository while the host guard exists, so the publish
switch is off and nothing is pushed or released.

Workaround: use a sandbox container.

Reference: [CONTRIBUTING, release workflow](CONTRIBUTING.md#release-workflow)

### A misspelled init answer key is ignored

`--promptString "varient=full"` applies the default profile variant without an error.

Workaround: run `kdf-verify.sh` with the `KDF_VERIFY_EXPECT_*` variables.

Reference: <https://www.chezmoi.io/reference/commands/init/>

### The strings "false" and "0" make an enabled flag

Only `false`, `0` and `""` make a disabled flag; the quoted strings count as enabled.

Workaround: write the flag value unquoted.

Reference: [CONTRIBUTING, feature flags](CONTRIBUTING.md#feature-flags)

### tools/neovim with install method mise fails on alpine

mise installs the glibc build of neovim, and there is no musl build.

Workaround: use install method `true` or `apk`.

Reference: <https://github.com/neovim/neovim/releases>

### tools/mise on debian and ubuntu needs extrepo

mise is not in the Debian or Ubuntu archive. It needs Debian 11+ or Ubuntu 22.04+.

Workaround: none needed; the `apt` dependencies script enables the mise repository with
`extrepo`.

Reference: <https://mise.jdx.dev/installing-mise.html>

### mise tools only in interactive zsh

`~/.zshrc` uses `mise activate`, not shims, so scripts do not see mise tools.

Workaround: in scripts, run `mise exec -- <tool>`.

Reference: <https://mise.jdx.dev/dev-tools/shims.html>

### compinit aborts on the CI runner

The GitHub Ubuntu image has a world-writable `/usr/share/zsh`.

Workaround: `sudo chmod -R go-w /usr/share/zsh` (the CI jobs do this).

Reference: <https://zsh.sourceforge.io/Doc/Release/Completion-System.html>

### macOS cannot run in a sandbox container

A sandbox container is Linux, with no systemd, GUI or 1Password app either.

Workaround: a macOS VM, such as [tart](https://tart.run) on Apple Silicon.

Reference: [`docs/SANDBOX.md`](docs/SANDBOX.md#limits)

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).
