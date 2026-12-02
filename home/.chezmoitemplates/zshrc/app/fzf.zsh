{{- $context := .context -}}
{{- if not (get . "disabled") }}
{{- includeTemplate "zshrc/helpers/h3" "Zinit Plugins - fzf" }}

## Setup fzf - fuzzy finder (required by lazyvim and zoxide)
## Key bindings: CTRL-T (files) and ALT-C (cd); CTRL-R is left to atuin
## https://github.com/junegunn/fzf
zinit ice {{- if hasKey . "lazy" | ternary (get . "lazy") true }} wait lucid{{- end }} as"command" \
  from"gh-r" bpick"fzf-*.tar.gz" pick="fzf" src"init.zsh" \
  atinit"typeset -g FZF_CTRL_R_COMMAND=''" \
  atclone"./fzf --zsh > init.zsh" atpull"%atclone"
zinit {{ get . "act" | default "light" }} junegunn/fzf

{{ end -}}
