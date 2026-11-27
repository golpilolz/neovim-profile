# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Plain Neovim 0.12 in a Docker image, run on the current directory through `bin/nvim-docker` or the shell alias in `README.md`. **The user is learning Neovim and builds the config in `nvim/init.lua` by hand.** It was deliberately reset to empty (no plugins, no options). Don't add plugins, options or keymaps on your own; explain and let the user write them unless they ask you to.

Image size matters (it's meant to be light): it holds only Neovim, git and ripgrep, at ~200 MB. Check `docker images neovim-profile` after adding packages.

## Commands

```sh
make build    # build image (passes host UID/GID)
make dev      # interactive run with ./nvim mounted live (iterate on init.lua without rebuilding)
make check    # headless startup with ./nvim mounted; exits non-zero if the config raises an error
```

## Architecture

**Dockerfile**: a `nvim` stage downloads the official release tarball (amd64/arm64 via `TARGETARCH`). The final `debian:trixie-slim` stage installs git and ripgrep, copies Neovim, creates user `dev` with the host UID/GID, and copies `nvim/` to `~/.config/nvim`. After installing git, it force-removes `perl`/`liberror-perl`/`git-man` (git hard-depends on perl, but only porcelain scripts use it). That leaves apt broken, so any later `apt-get install` on top of that stage needs `apt-get install --fix-broken` first. If the config later needs build tools (compilers, npm for language servers), add them in a separate builder stage, not the runtime image.

Inside the container the user is `dev` (`/home/dev`). The wrapper mounts `$PWD` at the same path, a named volume `neovim-profile-state` at `~/.local/state/nvim`, and `~/.gitconfig` read-only. `NVIM_DOCKER_DEV=1` mounts `./nvim` over the baked config. The same `docker run` flags appear as the alias in `README.md`; keep them in sync.

**CI** (`.github/workflows/docker.yml`): on changes to `Dockerfile`, `.dockerignore`, `nvim/**` or the workflow, builds with the GHA cache, runs a headless startup check, then pushes to Docker Hub as `golpilolz/neovim-profile` (`DOCKERHUB_USERNAME` variable or secret, `secrets.DOCKERHUB_TOKEN`). PRs build + check only. Docs-only changes don't publish. Published images use UID/GID 1000, amd64 only. Validate workflow edits with `docker run --rm -v "$PWD:/repo" -w /repo rhysd/actionlint:latest`.
