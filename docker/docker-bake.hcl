## The dotfiles image of each distro: target release of docker/*.Dockerfile, for linux/amd64 and
## linux/arm64. .github/workflows/release.yaml builds one target per distro and adds the tags,
## labels and annotations of docker/metadata-action. Build context: the repository root.
##
##   docker buildx bake --file docker/docker-bake.hcl          # every distro
##   docker buildx bake --file docker/docker-bake.hcl alpine   # one distro
##
## https://docs.docker.com/build/bake/

## Placeholder: docker/metadata-action fills it in CI
target "docker-metadata-action" {}

group "default" {
  targets = ["ubuntu", "debian", "alpine"]
}

target "image" {
  name       = distro
  matrix     = { distro = ["ubuntu", "debian", "alpine"] }
  inherits   = ["docker-metadata-action"]
  context    = "."
  dockerfile = distro == "alpine" ? "docker/alpine.Dockerfile" : "docker/debian.Dockerfile"
  target     = "release"
  platforms  = ["linux/amd64", "linux/arm64"]
  args = {
    IMAGE = "${distro}:latest"
  }
}
