## Sandbox image for trying the working copy on a real Linux system (see README.md).
## Only OS, user and chezmoi; dotfiles are NOT applied here. sandbox.sh syncs v2/ in and applies it.
## rsync keeps ~/.local/share/chezmoi (a real git repo) in sync with the read-only v2/ mount.
## Not published. The package lists mirror docker/Dockerfile*, so the docker profile has what it expects.
ARG IMAGE=ubuntu:latest
FROM ${IMAGE}

ARG USER=kamontat
ARG CHEZMOI_VERSION

ENV TZ="Asia/Bangkok"
ENV LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 LANGUAGE=en_US:en
ENV DEBIAN_FRONTEND=noninteractive

RUN if command -v apk >/dev/null; then \
    apk add --no-cache \
      bash build-base bzip2-dev ca-certificates \
      curl doas file git libffi-dev rsync \
      ncurses openssl-dev readline-dev \
      shadow sqlite-dev sudo tk-dev tzdata \
      xz-dev zlib-dev zsh zstd-dev \
    && adduser -D -h "/home/$USER" -s /bin/zsh -u 1000 "$USER"; \
  else \
    (grep -q ubuntu /etc/os-release && userdel -r ubuntu || true) \
    && apt-get update && apt-get install -y --no-install-recommends \
      acl build-essential bzip2 ca-certificates curl file \
      gawk git gnupg less locales \
      make netbase openssh-client patch \
      procps rsync sudo tzdata unzip \
      uuid-runtime jq zsh \
    && rm -rf /var/lib/apt/lists/* \
    && localedef -i en_US -f UTF-8 en_US.UTF-8 \
    && useradd --create-home --uid 1000 --shell /usr/bin/zsh "$USER"; \
  fi \
  && echo "$USER ALL=(ALL) NOPASSWD:ALL" >"/etc/sudoers.d/$USER" \
  && mkdir -p /home/linuxbrew

USER $USER
WORKDIR /home/$USER
ENV PATH="/home/$USER/.local/bin:$PATH"

## chezmoi source is a normal git repo at the default path, like after `chezmoi init kc-workspace`
RUN test -n "$CHEZMOI_VERSION" \
  && mkdir -p "$HOME/.local/share/chezmoi" "$HOME/.config/chezmoi" \
  && git init --quiet "$HOME/.local/share/chezmoi" \
  && sh -c "$(curl -fsSL get.chezmoi.io)" -- -b "$HOME/.local/bin" -t "v$CHEZMOI_VERSION"
