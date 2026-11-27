# syntax=docker/dockerfile:1
#
# Multi-stage build: compilers, npm and download tools only live in the
# builder stages; the final image holds Neovim, node, git, ripgrep, fd and the
# pre-built plugins / parsers / language servers.

ARG NVIM_VERSION=v0.12.6
# Some language servers (typescript, yaml) need node >= 22; Debian ships 20.
ARG NODE_IMAGE=node:24-trixie-slim

FROM ${NODE_IMAGE} AS node

# ---------------------------------------------------------------------------
# Fetch the official Neovim release.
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
      | tar -xz -C /opt/nvim --strip-components=1 \
 && rm -rf /opt/nvim/share/man

# ---------------------------------------------------------------------------
# Shared base: what the config needs at runtime.
#   git         lazy.nvim, gitsigns
#   node        node-based language servers
#   ripgrep/fd  telescope
# ---------------------------------------------------------------------------
FROM debian:trixie-slim AS base

ARG USERNAME=dev
ARG UID=1000
ARG GID=1000

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    COLORTERM=truecolor \
    PATH=/opt/lsp/bin:$PATH

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates git ripgrep fd-find \
 && ln -s /usr/bin/fdfind /usr/local/bin/fd \
 # git hard-depends on perl, but only its porcelain scripts (add -i,
 # send-email, svn...) use it; plumbing used by lazy/gitsigns does not. ~50 MB.
 && dpkg --remove --force-depends perl liberror-perl git-man \
 && rm -rf /var/lib/apt/lists/* /usr/share/doc /usr/share/man /usr/share/locale /usr/share/perl

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=nvim /opt/nvim /opt/nvim
RUN ln -s /opt/nvim/bin/nvim /usr/local/bin/nvim

# Non-root user matching the host UID/GID so files edited in mounted
# directories keep the right owner.
RUN (getent group "${GID}" || groupadd -g "${GID}" "${USERNAME}") \
 && useradd -m -u "${UID}" -g "${GID}" -s /bin/bash "${USERNAME}"

# ---------------------------------------------------------------------------
# Builder: installs plugins, compiles parsers / fzf-native, downloads tools.
# ---------------------------------------------------------------------------
FROM base AS builder

RUN apt-get update \
 # Reinstall what base force-removed (perl...) so apt is consistent again.
 && apt-get install -y --no-install-recommends --fix-broken \
 && apt-get install -y --no-install-recommends build-essential curl unzip gzip tar xz-utils \
 && rm -rf /var/lib/apt/lists/*

COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && npm install -g tree-sitter-cli \
 # html/css/json servers: mason ships one 96 MB copy of this package per
 # server, a single shared install saves ~190 MB (see config.languages).
 && npm install -g --prefix /opt/lsp vscode-langservers-extracted

ARG USERNAME=dev
USER ${USERNAME}
WORKDIR /home/${USERNAME}

COPY --chown=${UID}:${GID} nvim .config/nvim

# Respects nvim/lazy-lock.json when present.
RUN nvim --headless "+Lazy! install" +qa \
 && nvim --headless "+lua require('config.install').parsers()" \
 && nvim --headless "+lua require('config.install').tools()"

# Drop caches and files not needed at runtime. Plugin .git dirs go too: plugins
# are never updated inside the image (`make update` regenerates the lockfile
# from this stage, then rebuilds).
USER root
RUN cd /home/${USERNAME} \
 && rm -rf .local/share/nvim/mason/staging .npm .cache .local/state/nvim/* \
           .local/share/nvim/lazy/*/.git \
 && find .local/share/nvim/mason/packages /opt/lsp -type f \
      \( -name '*.map' -o -iname 'README*' -o -iname 'CHANGELOG*' -o -iname 'HISTORY*' \) -delete

# ---------------------------------------------------------------------------
# Runtime image
# ---------------------------------------------------------------------------
FROM base

ARG USERNAME=dev
ARG UID=1000
ARG GID=1000

COPY --from=builder /opt/lsp /opt/lsp

USER ${USERNAME}
WORKDIR /home/${USERNAME}

# Created in the image so a named volume mounted here inherits the ownership.
RUN mkdir -p .local/state/nvim .cache/nvim

COPY --from=builder --chown=${UID}:${GID} /home/${USERNAME}/.local/share/nvim .local/share/nvim
COPY --chown=${UID}:${GID} nvim .config/nvim

WORKDIR /workspace
ENTRYPOINT ["nvim"]
