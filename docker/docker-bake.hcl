# Build dotfiles images for each base image.
#   docker buildx bake --file docker/docker-bake.hcl            # all images
#   docker buildx bake --file docker/docker-bake.hcl alpine     # single image
# https://docs.docker.com/build/bake/

variable "KCDF_REPO" {
  default = "kc-workspace/dotfiles"
}
variable "KCDF_REF" {
  default = "branch/main"
}
variable "KCDF_SHA" {
  default = "latest"
}

## Placeholder target; tags, labels and annotations are injected by docker/metadata-action in CI
target "docker-metadata-action" {}

group "default" {
  targets = ["ubuntu", "debian", "alpine"]
}

target "image" {
  name       = distro
  matrix     = { distro = ["ubuntu", "debian", "alpine"] }
  inherits   = ["docker-metadata-action"]
  context    = "."
  dockerfile = distro == "alpine" ? "docker/Dockerfile.alpine" : "docker/Dockerfile"
  platforms  = ["linux/amd64", "linux/arm64"]
  args = {
    IMAGE     = "${distro}:latest"
    KCDF_REPO = KCDF_REPO
    KCDF_REF  = KCDF_REF
    KCDF_SHA  = KCDF_SHA
  }
}
