{{- $context := .context -}}
{{- if not (get . "disabled") }}
{{- includeTemplate "zshrc/helpers/h3" "Clean environments" }}

## For local site-functions path
unset __ZRC_FUNC

## Re-apply unique PATH and fpath; string assignments (e.g. brew shellenv)
## bypass typeset -U set in zshrc/zsh/path.zsh
path=($path)
fpath=($fpath)

{{ end -}}
