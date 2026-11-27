# Learning Neovim with this profile

The image ships plain Neovim 0.12 with no plugins and an empty config, so
everything you see is Neovim's own behaviour.

## Run it

```sh
v                         # an empty buffer in the current folder
v .                       # browse the current folder (built-in netrw)
v src/app.ts              # a file
v +42 src/app.ts          # a file at line 42
v a.ts b.ts -O            # two files side by side
```

`v` is the alias from the README. Only the current folder is visible inside
the container: start from the project root.

## Where to start

Inside Neovim:

| Command | What it is |
| --- | --- |
| `:Tutor` | Interactive tutorial, about 30 minutes. Start here. |
| `:help` | The manual. `:help <topic>` jumps to a topic, `<C-]>` follows a link, `<C-o>` goes back. |
| `:help quickref` | One-page overview of commands. |
| `:help lua-guide` | How to configure Neovim with Lua. |
| `:help nvim-defaults` | What Neovim sets up by default (options and mappings). |
| `:help lsp-quickstart` | Language servers, when you get there. |

`:q` quits, `:q!` quits without saving, `:w` saves.

## Growing the config

1. Run `make dev` from this repo: `nvim/init.lua` is mounted live.
2. Add a line to `nvim/init.lua`, for example `vim.o.number = true`.
3. Restart Neovim (or `:source %` from inside `init.lua`) to see the change.
4. `make check` catches errors; `make build` bakes the config into the image.

Only Neovim, git and ripgrep are in the image. Anything else the config needs
later (language servers, formatters, plugin build tools) has to be added to
the `Dockerfile`.

## Built-in features worth knowing

These work with no config at all:

| Key / command | Action |
| --- | --- |
| `:e .` or `:Explore` | Browse files (netrw) |
| `:grep foo` | Search the project with ripgrep, results in the quickfix list |
| `]q` / `[q` | Next / previous quickfix result |
| `gcc` / `gc{motion}` | Toggle comment |
| `:terminal` | Shell inside Neovim (`<C-\><C-n>` to leave terminal mode) |
| `u` / `<C-r>` | Undo / redo |
| `<C-w>v` / `<C-w>s` | Split vertically / horizontally |
| `<C-w>w` | Next window |

Syntax highlighting works out of the box for common languages (Vim's
built-in syntax files). Tree-sitter highlighting, which is more precise, is
on by default only for Lua, Markdown and help files; other languages need
their parser added to the image.
