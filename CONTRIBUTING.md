# Contributing guides

## Sandbox

This source applies only inside the docker sandbox; on any other machine the host guard makes
chezmoi do nothing (see [README](README.md#host-guard)).

```shell
mise run sandbox:start alpine --apply   # init + apply, then a shell in the container
mise run sandbox:stop                   # throw it away
```

More in [`sandbox/README.md`](sandbox/README.md).

## Tests

```shell
bash tests/chezmoi/run-all.sh          # chezmoi behavior the design relies on
bash tests/source/run-all.sh           # the real home/: host guard, helpers, flags, data
```

Both use an isolated temp source, destination, config and state. See
[`tests/chezmoi/README.md`](tests/chezmoi/README.md) to add a scenario.

## CI

`.github/workflows/main.yaml` runs both suites, then applies the source for real on the GitHub
runner and checks the result with `chezmoi verify --exclude scripts` and
`~/.local/bin/kdf-verify.sh`, which that apply installs: job `lite` on a pull request into `main`
or `feat/v2-redesign`, job `full` on a push to `main` or `feat/v2-redesign`. Job `lint` runs
MegaLinter (actionlint, shellcheck, yamllint, markdownlint) on both; run the same linters locally
with:

```shell
mise run linters
```

Steps and local checks are in the [README](README.md#ci).

## Chezmoi templates

Supports function in templates:

1. text/template: <https://pkg.go.dev/text/template>
2. sprig: <https://masterminds.github.io/sprig/>
3. internal: <https://www.chezmoi.io/reference/templates/functions/> (check sidebar)

## Chezmoi data

> <https://www.chezmoi.io/reference/special-files/chezmoidata-format/>

YAML files are support YAML anchors for reusing configuration
