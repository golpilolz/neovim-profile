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

### Using the published image (no clone needed)

CI pushes the image to Docker Hub as
[`golpilolz/neovim-profile`](https://hub.docker.com/r/golpilolz/neovim-profile)
(`latest` from `main`, `X.Y.Z` / `X.Y` from `vX.Y.Z` tags, plus
`sha-<commit>`). Add this alias to `~/.bashrc` / `~/.zshrc`:

```sh
alias v='docker run --rm -it -e TERM -e COLORTERM=truecolor -v "$PWD:$PWD" -w "$PWD" -v neovim-profile-state:/home/dev/.local/state/nvim golpilolz/neovim-profile:latest'
```

Then `v` edits the current folder and `v src/app.ts` opens a file. Keep the
single quotes so `$PWD` is expanded when you run `v`, not when the alias is
defined. To pass your git identity too, add
`-v "$HOME/.gitconfig:/home/dev/.gitconfig:ro"` (only if the file exists,
otherwise Docker creates a directory in its place).

With a clone of this repo, `bin/nvim-docker` does the same thing:
`NVIM_DOCKER_IMAGE=golpilolz/neovim-profile:latest nvim-docker`.

The published image runs as UID/GID 1000 (check with `id -u`). If your host
user differs, build locally with `make build` so edited files keep the right
owner.

## What's inside

- **Plugins** (lazy.nvim): tokyonight, treesitter, mason + lspconfig, blink.cmp,
  conform (format on save), telescope, oil, gitsigns, which-key, lualine.
- **Languages**: listed in `nvim/lua/config/languages.lua` — parsers, language
  servers and formatters are installed at build time, not at runtime.
- **Clipboard**: yanks go to the host clipboard through OSC 52 (needs a terminal
  that supports it). Paste from the host with your terminal's paste shortcut.
- Icons need a Nerd Font in the host terminal.

## Documentation

- [Usage guide](docs/usage.md): running it, everyday workflows, supported
  languages, troubleshooting.
- [Shortcuts](docs/keymaps.md): every shortcut, grouped by task.

Most used (leader = Space; press it alone to list everything):

| Key | Action |
| --- | --- |
| `<leader><space>` / `<leader>fg` | Find files / search text |
| `-` | File explorer |
| `gd` / `grr` / `K` | Definition / references / documentation |
| `grn` / `gra` | Rename / code actions |
| `]d` / `<leader>xe` | Next diagnostic / show it |
| `<leader>lf` | Format |

## Development

```sh
make dev       # run with ./nvim mounted live: config edits without rebuilding
make check     # headless startup check (plugins, executables, errors)
make update    # update plugins to latest, rewrite nvim/lazy-lock.json, rebuild
```
