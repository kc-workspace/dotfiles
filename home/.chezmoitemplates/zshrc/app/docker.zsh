{{- $context := .context -}}
{{- if not (get . "disabled") }}
{{- includeTemplate "zshrc/helpers/h3" "Docker CLI" }}

## Setup docker cli (on user mode)
docker_bin="$HOME/.docker/bin"
if [ -d "$docker_bin" ]; then
  __zrc_path_append "$docker_bin"
fi
unset docker_bin

{{ end -}}
