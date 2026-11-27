# neovim-profile

A Neovim 0.12 setup packaged as a small Docker image. Run it from any folder
to edit that folder; nothing is installed on the host besides Docker.

## Usage

```sh
make build     # build the image (uses your UID/GID so edited files keep your ownership)
make install   # symlink bin/nvim-docker into ~/.local/bin
```

Then from any project:

```sh
nvim-docker            # edit the current directory
nvim-docker src/app.ts # open a file
```

or as an alias in `~/.bashrc` / `~/.zshrc`:

```sh
alias v='nvim-docker'
```

The current directory is mounted at the same path inside the container. Files
outside it are not reachable. Undo history and shada persist in the
`neovim-profile-state` Docker volume; `~/.gitconfig` is mounted read-only.

### Using the published image

CI pushes the image to Docker Hub as `<namespace>/neovim-profile` (`latest`
from `main`, `X.Y.Z` / `X.Y` from `vX.Y.Z` tags, plus `sha-<commit>`). To use
it instead of a local build:

```sh
export NVIM_DOCKER_IMAGE=<namespace>/neovim-profile:latest
nvim-docker
```

The published image runs as UID/GID 1000. If your host user differs, build
locally with `make build` so edited files keep the right owner.

## What's inside

- **Plugins** (lazy.nvim): tokyonight, treesitter, mason + lspconfig, blink.cmp,
  conform (format on save), telescope, oil, gitsigns, which-key, lualine.
- **Languages**: listed in `nvim/lua/config/languages.lua` — parsers, language
  servers and formatters are installed at build time, not at runtime.
- **Clipboard**: yanks go to the host clipboard through OSC 52 (needs a terminal
  that supports it). Paste from the host with your terminal's paste shortcut.
- Icons need a Nerd Font in the host terminal.

## Keys (leader = space)

| Key | Action |
| --- | --- |
| `<leader><space>` / `<leader>fg` | find files / live grep |
| `<leader>fb` `fr` `fh` `fd` `fs` | buffers, recent, help, diagnostics, symbols |
| `-` | file explorer (oil) |
| `gd` `grr` `gri` `grn` `gra` `K` | definition, references, implementation, rename, code action, hover |
| `<leader>lf` | format |
| `]h` `[h` `<leader>g…` | git hunks |

`<leader>` alone shows everything through which-key.

## Development

```sh
make dev       # run with ./nvim mounted live: config edits without rebuilding
make check     # headless startup check (plugins, executables, errors)
make update    # update plugins to latest, rewrite nvim/lazy-lock.json, rebuild
```
