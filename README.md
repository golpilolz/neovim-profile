# neovim-profile

Plain Neovim 0.12 in a small Docker image (Neovim, git, ripgrep). Run it from
any folder to edit that folder; nothing is installed on the host besides
Docker.

The config in `nvim/init.lua` is empty on purpose: Neovim runs with its
defaults, and the config grows by hand while learning.

## Usage

### Published image

CI pushes the image to Docker Hub as
[`golpilolz/neovim-profile`](https://hub.docker.com/r/golpilolz/neovim-profile)
(`latest` from `main`, `X.Y.Z` / `X.Y` from `vX.Y.Z` tags, plus
`sha-<commit>`). Add this alias to `~/.bashrc` / `~/.zshrc`:

```sh
alias v='docker run --rm -it -e TERM -e COLORTERM=truecolor -v "$PWD:$PWD" -w "$PWD" -v neovim-profile-state:/home/dev/.local/state/nvim golpilolz/neovim-profile:latest'
```

Then `v .` browses the current folder and `v src/app.ts` opens a file. Keep the
single quotes so `$PWD` is expanded when you run `v`, not when the alias is
defined. To pass your git identity too, add
`-v "$HOME/.gitconfig:/home/dev/.gitconfig:ro"` (only if the file exists,
otherwise Docker creates a directory in its place).

The published image runs as UID/GID 1000 (check with `id -u`). If your host
user differs, build locally so edited files keep the right owner.

### Local build

```sh
make build     # build the image (uses your UID/GID)
make install   # symlink bin/nvim-docker into ~/.local/bin
nvim-docker    # edit the current directory
```

The current directory is mounted at the same path inside the container. Files
outside it are not reachable. Undo history and shada persist in the
`neovim-profile-state` Docker volume; `~/.gitconfig` is mounted read-only.

## Editing the config

```sh
make dev       # run with ./nvim mounted live: edit nvim/init.lua, restart, see the change
make check     # headless startup with ./nvim; fails on any config error
make build     # bake the config into the image
```

See [docs/usage.md](docs/usage.md) for where to start learning.
