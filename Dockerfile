# syntax=docker/dockerfile:1
#
# Plain Neovim in a small image: the official release, git and ripgrep
# (used by :grep when present), and the config from ./nvim.

ARG NVIM_VERSION=v0.12.6

# ---------------------------------------------------------------------------
# Fetch the official Neovim release (download tools stay in this stage).
# ---------------------------------------------------------------------------
FROM debian:trixie-slim AS nvim

ARG NVIM_VERSION
ARG TARGETARCH

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl \
 && case "${TARGETARCH:-amd64}" in \
      amd64) arch=x86_64 ;; \
      arm64) arch=arm64 ;; \
      *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
    esac \
 && mkdir /opt/nvim \
 && curl -fsSL "https://github.com/neovim/neovim/releases/download/${NVIM_VERSION}/nvim-linux-${arch}.tar.gz" \
      | tar -xz -C /opt/nvim --strip-components=1

# ---------------------------------------------------------------------------
# Runtime image
# ---------------------------------------------------------------------------
FROM debian:trixie-slim

ARG USERNAME=dev
ARG UID=1000
ARG GID=1000

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    COLORTERM=truecolor

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates git ripgrep \
 # git hard-depends on perl, but only its porcelain scripts (add -i,
 # send-email, svn...) use it. ~50 MB.
 && dpkg --remove --force-depends perl liberror-perl git-man \
 && rm -rf /var/lib/apt/lists/* /usr/share/doc /usr/share/locale /usr/share/perl

COPY --from=nvim /opt/nvim /opt/nvim
RUN ln -s /opt/nvim/bin/nvim /usr/local/bin/nvim

# Non-root user matching the host UID/GID so files edited in mounted
# directories keep the right owner.
RUN (getent group "${GID}" || groupadd -g "${GID}" "${USERNAME}") \
 && useradd -m -u "${UID}" -g "${GID}" -s /bin/bash "${USERNAME}"

USER ${USERNAME}
WORKDIR /home/${USERNAME}

# Created in the image so a named volume mounted here inherits the ownership.
RUN mkdir -p .local/state/nvim

COPY --chown=${UID}:${GID} nvim .config/nvim

WORKDIR /workspace
ENTRYPOINT ["nvim"]
