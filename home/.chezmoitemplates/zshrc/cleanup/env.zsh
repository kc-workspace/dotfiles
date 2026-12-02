{{- $context := .context -}}
{{- if not (get . "disabled") }}
{{- includeTemplate "zshrc/helpers/h3" "Clean environments" }}

## For local site-functions path
unset __ZRC_FUNC

## For PATH helpers (zshrc/zsh/path.zsh)
unfunction __zrc_path_prepend __zrc_path_append __zrc_fpath_prepend __zrc_fpath_append

{{ end -}}
