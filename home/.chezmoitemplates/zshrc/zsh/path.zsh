{{- $context := .context -}}
{{- if not (get . "disabled") }}
{{- includeTemplate "zshrc/helpers/h2" "Zsh PATH" }}

## Keep PATH and fpath unique; login shells (path_helper + brew shellenv)
## and nested shells (inherited PATH) would otherwise add duplicates.
## NOTE: -U only applies on array assignment (path=...), not on PATH="...",
##       so prefer array form; zshrc/cleanup/env.zsh re-applies it at the end.
typeset -gU path fpath

## Setup XDG bin
[ -d "$XDG_BIN_HOME" ]  || mkdir -p "$XDG_BIN_HOME"
path=("$XDG_BIN_HOME" $path)

## Setup ZRC completions
[ -d "$__ZRC_FUNC" ] || mkdir -p "$__ZRC_FUNC"
fpath+="$__ZRC_FUNC"

{{ end -}}
