{{- $context := .context -}}
{{- if not (get . "disabled") }}
{{- includeTemplate "zshrc/helpers/h3" "Neovim" }}

## Setup nvim as default editor (installed by brew, or apk on alpine)
## https://github.com/neovim/neovim
export EDITOR=nvim
export ZVM_VI_EDITOR=nvim

## Setup vim alternative alias
alias v="nvim"

{{ end -}}
