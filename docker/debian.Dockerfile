## Image for ubuntu and debian (apt). Build context: the repository root.
##
##   docker buildx build --load -f docker/debian.Dockerfile --target sandbox \
##     --build-arg IMAGE=ubuntu:latest -t kdf-sandbox:ubuntu .
##
## Stages:
##   base     OS, user kamontat with sudo, chezmoi; nothing applied
##   sandbox  base + host guard marker; sandbox:start mounts the repo and applies it at runtime
##   release  base + the source, the dotfiles image (docker/docker-bake.hcl); no marker
##
## alpine.Dockerfile is the same after its OS block; keep the two in step.

ARG IMAGE=debian:latest
FROM ${IMAGE} AS base

ARG USER=kamontat
ENV TZ="Asia/Bangkok"
ENV LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 LANGUAGE=en_US:en
ENV DEBIAN_FRONTEND=noninteractive

## ---- OS: apt ----
## ubuntu 23.04+ ships a user `ubuntu` with UID 1000; remove it so ours gets 1000.
## build-essential: homebrew. locales + localedef: zsh completion needs a UTF-8 locale.
## rsync: the sandbox copy loop.
RUN (grep -q ubuntu /etc/os-release && userdel -r ubuntu || true) \
  && apt-get update && apt-get install -y --no-install-recommends \
    acl build-essential bzip2 ca-certificates curl file \
    gawk git gnupg jq less locales \
    make netbase openssh-client patch \
    procps rsync sudo tzdata unzip \
    uuid-runtime zsh \
  && rm -rf /var/lib/apt/lists/* \
  && localedef -i en_US -f UTF-8 en_US.UTF-8 \
  && useradd --create-home --uid 1000 --shell /usr/bin/zsh "$USER"

## ---- shared ----
RUN echo "$USER ALL=(ALL) NOPASSWD:ALL" >"/etc/sudoers.d/$USER" \
  && mkdir -p /home/linuxbrew

USER $USER
WORKDIR /home/$USER
ENV PATH="/home/$USER/.local/bin:$PATH"

## chezmoi at the version of .chezmoiversion (bind mount: the file is not kept in the image).
## The source dir is a normal git repo at the default path, like after `chezmoi init kc-workspace`.
RUN --mount=type=bind,source=.chezmoiversion,target=/tmp/.chezmoiversion \
  mkdir -p "$HOME/.local/share/chezmoi" "$HOME/.config/chezmoi" \
  && git init --quiet "$HOME/.local/share/chezmoi" \
  && sh -c "$(curl -fsSL get.chezmoi.io)" -- -b "$HOME/.local/bin" -t "v$(cat /tmp/.chezmoiversion)"

FROM base AS sandbox

## Host guard marker: home/.chezmoi.yaml.tmpl and home/.chezmoiignore do nothing without it.
## No DOCKER=true here: sandbox:start sets the profile env (docker | machine | actions) per
## container.
RUN sudo touch /etc/kdf-sandbox

FROM base AS release

## The dotfiles image: pushed to ghcr.io/kc-workspace/dotfiles and kamontat/dotfiles by
## .github/workflows/release.yaml, built through docker/docker-bake.hcl. No host guard marker
## here, so `chezmoi init` would fail: the apply stays commented out until the host guard is
## removed, and until then the image holds the source only. DOCKER=true is given to the apply
## alone, so it picks the profile name docker without setting it for the containers.
ARG USER=kamontat
COPY --chown=$USER . /home/$USER/.local/share/chezmoi
# RUN DOCKER=true chezmoi init --apply --force --promptDefaults
CMD ["zsh"]
