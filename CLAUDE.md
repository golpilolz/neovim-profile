# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A Neovim 0.12 config (`nvim/`) baked into a Docker image, run on the current directory through `bin/nvim-docker` (intended to be used behind a shell alias). **Image size is a primary constraint**: the user wants the image as light as possible, so check `docker images neovim-profile` after changes that add packages, plugins or tools.

## Commands

```sh
make build    # build image (passes host UID/GID)
make check    # headless startup check against ./nvim mounted live; exits non-zero on errors,
              # uninstalled plugins, or missing executables (config.languages.executables)
make dev      # interactive run with ./nvim mounted (iterate on Lua without rebuilding)
make update   # delete lazy-lock.json, build the `builder` stage, extract the new lockfile, rebuild
```

`make check` runs the local `neovim-profile:latest` image with `./nvim` mounted, so Lua changes are checked without rebuilding, but Dockerfile or `languages.lua` tool/parser changes need `make build` first.

Adding a language: add its parser, mason package and binary to `nvim/lua/config/languages.lua` (`parsers`, `tools`, `executables`), map its formatter in `nvim/lua/plugins/format.lua`, then `make build && make check`. Adding a plugin: a new file in `nvim/lua/plugins/` is picked up automatically (lazy.nvim `import = "plugins"`); run `make update` or `make build` so `lazy-lock.json` stays committed and in sync.

Manual test of LSP/treesitter on a file: `docker run --rm -v "$PWD:$PWD" -w "$PWD" -v <repo>/nvim:/home/dev/.config/nvim neovim-profile --headless -c 'edit f.lua' -c 'lua ...' -c 'qa!'`.

## Architecture

**Dockerfile stages**: `node` (official node image, only the `node` binary is copied — typescript/yaml servers need node ≥ 22, Debian has 20) → `nvim` (downloads release tarball) → `base` (runtime deps + user `dev` with host UID) → `builder` (compilers, npm, tree-sitter CLI; installs everything) → final (copies `~/.local/share/nvim` and `/opt/lsp` from builder). Anything only needed to *install* belongs in `builder`, never `base`.

Size tricks that look odd but are deliberate:
- `base` force-removes `perl`/`liberror-perl`/`git-man` (git hard-depends on perl but plugins only use plumbing). Consequence: apt is in a broken state in `base`, so `builder` must run `apt-get install --fix-broken` before installing anything.
- Plugin `.git` dirs are deleted in the image, so plugins can't be updated inside a container — that's why `make update` works through the builder stage.
- html/cssls/jsonls come from one global `npm install --prefix /opt/lsp vscode-langservers-extracted` instead of mason (mason ships a 96 MB copy per server). They're enabled explicitly via `languages.servers`.
- blink.cmp uses the Lua fuzzy matcher so it never downloads its Rust binary at runtime.

**Language support is driven by `nvim/lua/config/languages.lua`**: `parsers` (nvim-treesitter main branch), `tools` (mason package names; mason-lspconfig auto-enables installed servers, `stylua` excluded as LSP), `servers` (non-mason servers), `executables` (asserted by `make check`). Formatters → filetypes mapping lives in `plugins/format.lua` (conform).

**`nvim/lua/config/install.lua`** holds the headless build steps (`parsers()`, `tools()`, `check()`). They call `cquit 1` on failure so `docker build` stops — a plain `nvim --headless +cmd +qa` exits 0 even when the command errors. Mason installs go through the registry API rather than `:MasonInstall`, which turns npm warnings into fatal errors.

Mason and nvim-treesitter are `lazy = false` on purpose: mason must add its `bin/` to PATH at startup, and the build steps call them headless.

**CI** (`.github/workflows/docker.yml`): on changes to `Dockerfile`, `.dockerignore`, `nvim/**` or the workflow, builds with the GHA cache, runs `config.install.check()` in the built image, then pushes to Docker Hub (`DOCKERHUB_USERNAME` variable or secret + `/neovim-profile`, `secrets.DOCKERHUB_TOKEN`). PRs build + check only. Published as `golpilolz/neovim-profile` on Docker Hub (the username appears to be stored as a secret, so it may show as `***` in CI logs). README-only changes don't trigger a publish. Published images use the default UID/GID 1000. amd64 only (the Dockerfile handles arm64 but it isn't built in CI). Validate edits with `docker run --rm -v "$PWD:/repo" -w /repo rhysd/actionlint:latest`.

Inside the container the user is `dev` (`/home/dev`); the wrapper mounts `$PWD` at the same path, a named volume `neovim-profile-state` at `~/.local/state/nvim`, and `~/.gitconfig` read-only. `NVIM_DOCKER_DEV=1` mounts `./nvim` over the baked config. The same `docker run` flags also appear as the shell alias in `README.md` and `docs/usage.md`; keep them in sync. `docs/keymaps.md` documents every shortcut (profile + plugin defaults + Neovim built-ins): update it when changing keymaps in `nvim/lua/config/keymaps.lua`, `autocmds.lua` or plugin specs.
