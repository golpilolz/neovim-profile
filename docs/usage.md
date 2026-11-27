# Usage guide

## Run it

From the folder you want to edit:

```sh
docker run --rm -it -e TERM -e COLORTERM=truecolor \
  -v "$PWD:$PWD" -w "$PWD" \
  -v neovim-profile-state:/home/dev/.local/state/nvim \
  golpilolz/neovim-profile:latest
```

Or once, in `~/.bashrc` / `~/.zshrc`:

```sh
alias v='docker run --rm -it -e TERM -e COLORTERM=truecolor -v "$PWD:$PWD" -w "$PWD" -v neovim-profile-state:/home/dev/.local/state/nvim golpilolz/neovim-profile:latest'
```

| Command | Opens |
| --- | --- |
| `v` | The current folder (file explorer) |
| `v src/app.ts` | A file |
| `v src/app.ts src/app.test.ts -O` | Two files side by side |
| `v +42 src/app.ts` | A file at line 42 |

What the flags do:

- `-v "$PWD:$PWD" -w "$PWD"`: only the current folder is visible inside the
  container, at the same path as on the host. Open Neovim from the project
  root so language servers see the whole project.
- `-v neovim-profile-state:...`: keeps undo history, recent files and marks
  between runs. Delete it with `docker volume rm neovim-profile-state`.
- Optional `-v "$HOME/.gitconfig:/home/dev/.gitconfig:ro"`: your git name and
  settings inside the container.

Update to the latest image with `docker pull golpilolz/neovim-profile:latest`.

## Everyday workflows

All shortcuts are listed in [keymaps.md](keymaps.md).

**Open a file.** `<space><space>` and type part of the name. `<space>fr` for
recent files, `<space>fb` for files already open.

**Search the project.** `<space>fg` and type; `<C-q>` sends the results to the
quickfix list, then `]q` / `[q` walks through them.

**Manage files.** `-` opens the current file's folder in oil. Edit the
listing like text (rename, delete or add lines) and `:w` to apply.

**Read and change code.** `gd` jumps to a definition, `<C-o>` jumps back.
`grr` lists references, `K` shows documentation, `grn` renames a symbol in
every file, `gra` offers fixes and refactorings.

**Fix errors.** Diagnostics appear at the end of the line. `]d` jumps to the
next one, `<space>xe` shows the full message, `gra` lists available fixes.

**Format.** Files are formatted on save. `<space>lf` formats without saving.

**Review git changes.** Changed lines are marked in the left column. `]h`
jumps to the next change, `<space>gp` previews it, `<space>gr` undoes it.

**Copy to the host.** Any yank (`y`) also lands in the host clipboard.

## Supported languages

| Language | Highlighting | Language server | Formatter |
| --- | --- | --- | --- |
| PHP | yes | intelephense | (language server) |
| Twig | yes | none | none |
| JavaScript / TypeScript / TSX | yes | typescript-language-server | prettier |
| HTML / CSS | yes | vscode-html / vscode-css | prettier |
| JSON | yes | vscode-json | prettier |
| YAML | yes | yaml-language-server | prettier |
| Lua | yes | lua-language-server | stylua |
| Bash | yes | bash-language-server | shfmt |
| Dockerfile | yes | dockerfile-language-server | (language server) |
| Markdown | yes | marksman | prettier |
| SQL, TOML, XML, Make, diff, gitcommit | yes | none | none |

Adding a language means rebuilding the image; see the README's Development
section.

## Requirements on the host

- **Docker.**
- **A Nerd Font** in the terminal, otherwise icons show as boxes.
- **A terminal with OSC 52 support** for clipboard copy (kitty, WezTerm,
  Alacritty, foot, Ghostty, iTerm2, Windows Terminal, recent GNOME Terminal…).
  Inside tmux, enable `set -g set-clipboard on`.
- **UID 1000** for the published image (`id -u`). Otherwise build locally with
  `make build`, or saved files will belong to another user.

## Troubleshooting

| Problem | Check |
| --- | --- |
| No completion / `gd` does nothing | `:checkhealth vim.lsp`: is a server attached? Start from the project root. |
| File not formatted on save | `:ConformInfo` |
| No syntax highlighting | `:InspectTree`; the parser may not be in the image |
| Copy doesn't reach the host | Terminal OSC 52 support, tmux `set-clipboard` |
| Saved files owned by another user | Your UID isn't 1000: build locally |
| Can't open a file outside the folder | Only the current folder is mounted; start `v` higher up |
| General check | `:checkhealth` |

Plugins and tools can't be installed or updated from inside the container
(`:Lazy update`, `:MasonInstall`): changes are lost on exit. Change the
config and rebuild the image instead.
