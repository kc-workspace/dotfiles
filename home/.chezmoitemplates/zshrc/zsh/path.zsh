{{- $context := .context -}}
{{- if not (get . "disabled") }}
{{- includeTemplate "zshrc/helpers/h2" "Zsh PATH" }}

## PATH helpers; always check before adding to avoid duplicates
## (login shells already have entries from path_helper, nested shells inherit PATH).
## Prepend moves an existing entry to the front so its priority is kept.
## Removed again in zshrc/cleanup/env.zsh.
__zrc_path_prepend() {
  local dir="$1" p=":$PATH:"
  case "$p" in
    ":$dir:"*) return 0 ;;
  esac
  while [[ "$p" == *":$dir:"* ]]; do
    p="${p//:$dir:/:}"
  done
  p="${p#:}"
  PATH="$dir${p:+:${p%:}}"
}
__zrc_path_append() {
  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="${PATH:+$PATH:}$1" ;;
  esac
}
__zrc_fpath_prepend() {
  (( ${fpath[(Ie)$1]} )) || fpath=("$1" $fpath)
}
__zrc_fpath_append() {
  (( ${fpath[(Ie)$1]} )) || fpath+=("$1")
}

## Setup XDG bin
[ -d "$XDG_BIN_HOME" ]  || mkdir -p "$XDG_BIN_HOME"
__zrc_path_prepend "$XDG_BIN_HOME"

## Setup ZRC completions
[ -d "$__ZRC_FUNC" ] || mkdir -p "$__ZRC_FUNC"
__zrc_fpath_append "$__ZRC_FUNC"

{{ end -}}
