{{- if not (get . "disabled") }}
{{- $context := .context -}}
{{- includeTemplate "zshrc/helpers/h3" "HomeBrew" }}

## Setup brew alias and completions
{{ includeTemplate "shell/helpers/brewSetup" (dict
	"context" $context
	"env" false
  "verify" false
) }}
if [ -f "$brew_cmd" ]; then
  ## brew shellenv always prepends PATH and fpath, so set those with checks instead
  eval "$("$brew_cmd" shellenv zsh | grep -v -e '^export PATH=' -e '^fpath\[')"
  __zrc_fpath_prepend "$HOMEBREW_PREFIX/share/zsh/site-functions"
  __zrc_path_prepend "$HOMEBREW_PREFIX/sbin"
  __zrc_path_prepend "$HOMEBREW_PREFIX/bin"
fi
{{ includeTemplate "shell/helpers/brewCleanup" (dict
	"context" $context
) }}

{{ end -}}
