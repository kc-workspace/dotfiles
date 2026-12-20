# Contributing guides

v1 (the previous dotfiles) is at git tag `v2026.12.1`.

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
bash tests/source/01-host-guard.sh     # host guard on the real home/
```

Both use an isolated temp source, destination, config and state. See
[`tests/chezmoi/README.md`](tests/chezmoi/README.md) to add a scenario.

## Chezmoi templates

Supports function in templates:

1. text/template: https://pkg.go.dev/text/template
2. sprig: https://masterminds.github.io/sprig/
3. internal: https://www.chezmoi.io/reference/templates/functions/ (check sidebar)

## Chezmoi data

> https://www.chezmoi.io/reference/special-files/chezmoidata-format/

YAML files are support YAML anchors for reusing configuration
