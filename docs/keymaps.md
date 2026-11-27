# Shortcuts

`<leader>` is **Space**. Press it and wait: which-key lists every leader
shortcut. `<C-x>` means Ctrl+x, `<M-x>` means Alt+x.

Shortcuts marked *(built-in)* come with Neovim 0.12 itself; the others are
defined by this profile or its plugins.

- [Files and search](#files-and-search)
- [File explorer (oil)](#file-explorer-oil)
- [Code navigation (LSP)](#code-navigation-lsp)
- [Diagnostics](#diagnostics)
- [Completion and snippets](#completion-and-snippets)
- [Formatting and editing](#formatting-and-editing)
- [Git](#git)
- [Windows, buffers and lists](#windows-buffers-and-lists)
- [Treesitter selection](#treesitter-selection)

## Files and search

| Key | Action |
| --- | --- |
| `<leader><space>` | Find files |
| `<leader>ff` | Find files, including hidden ones |
| `<leader>fg` | Search text in the project (live grep) |
| `<leader>fw` | Search the word under the cursor |
| `<leader>fb` | Open buffers |
| `<leader>fr` | Recent files |
| `<leader>fs` | Symbols in the current file |
| `<leader>fd` | Diagnostics |
| `<leader>fh` | Help pages |
| `<leader>fk` | Search all shortcuts |

`.git/`, `node_modules/` and `vendor/` are excluded from the searches.

### Inside a picker

| Key | Action |
| --- | --- |
| type | Filter results |
| `<C-n>` / `<C-p>`, `<Down>` / `<Up>` | Next / previous result |
| `<CR>` | Open |
| `<C-v>` / `<C-x>` / `<C-t>` | Open in vertical split / horizontal split / tab |
| `<C-u>` / `<C-d>` | Scroll preview up / down |
| `<Tab>` / `<S-Tab>` | Mark / unmark result (multi-select) |
| `<C-q>` | Send all results to the quickfix list |
| `<M-q>` | Send marked results to the quickfix list |
| `<C-/>` | Show picker shortcuts |
| `<Esc>` (normal mode) / `<C-c>` | Close |

## File explorer (oil)

oil shows a directory as a normal buffer: **edit the text to change files**,
then `:w` to apply. Rename a line to rename a file, delete a line to delete
it, add a line ending in `/` to create a directory.

| Key | Action |
| --- | --- |
| `-` | Open the parent directory (from any file) |
| `<CR>` | Open file / enter directory |
| `-` | Go up one directory (inside oil) |
| `_` | Go to the working directory |
| `<C-s>` / `<C-h>` / `<C-t>` | Open in vertical split / horizontal split / tab |
| `<C-p>` | Preview |
| `g.` | Show / hide hidden files (shown by default) |
| `gs` | Change sort order |
| `<C-l>` | Refresh |
| `<C-c>` | Close oil |
| `g?` | Show all oil shortcuts |

In oil buffers, `<C-h>` and `<C-l>` are taken by oil, so the window
navigation shortcuts below don't apply there.

## Code navigation (LSP)

Available when a language server is attached to the buffer.

| Key | Action |
| --- | --- |
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `grr` | References *(built-in)* |
| `gri` | Implementations *(built-in)* |
| `grt` | Type definition *(built-in)* |
| `gO` | Symbols in the current file *(built-in)* |
| `K` | Hover documentation *(built-in)* |
| `grn` | Rename symbol *(built-in)* |
| `gra` | Code actions, also in visual mode *(built-in)* |
| `grx` | Run code lens *(built-in)* |
| `<C-s>` (insert) | Signature help *(built-in)* |
| `<leader>lh` | Toggle inlay hints |
| `<C-o>` / `<C-i>` | Jump back / forward *(built-in)* |

## Diagnostics

| Key | Action |
| --- | --- |
| `]d` / `[d` | Next / previous diagnostic *(built-in)* |
| `]D` / `[D` | Last / first diagnostic *(built-in)* |
| `<leader>xe` or `<C-w>d` | Show diagnostics for the line |
| `<leader>xd` | All diagnostics of the buffer in the location list |
| `<leader>fd` | Search diagnostics (picker) |

## Completion and snippets

The completion menu opens automatically while typing.

| Key | Action |
| --- | --- |
| `<C-y>` | Accept the selected item |
| `<C-n>` / `<C-p>`, `<Down>` / `<Up>` | Next / previous item |
| `<C-space>` | Open the menu / toggle documentation |
| `<C-e>` | Close the menu |
| `<C-f>` / `<C-b>` | Scroll documentation down / up |
| `<Tab>` / `<S-Tab>` | Next / previous snippet field |
| `<C-k>` | Show / hide signature help |

Brackets and quotes are closed automatically (mini.pairs).

## Formatting and editing

| Key | Action |
| --- | --- |
| `<leader>lf` | Format the buffer |
| `:w` | Write (formats on save) |
| `<leader>w` / `<leader>q` | Write / quit |
| `gcc` / `gc{motion}` / `gc` (visual) | Toggle comment *(built-in)* |
| `<` / `>` (visual) | Indent, keeping the selection |
| `[<space>` / `]<space>` | Add an empty line above / below *(built-in)* |
| `<Esc>` | Clear search highlight |
| `u` / `<C-r>` | Undo / redo (history kept between sessions) |

Formatters: stylua (Lua), shfmt (shell), prettier (JS/TS, JSON, YAML,
Markdown, CSS, HTML); other languages use their language server.

Yanking also copies to the host clipboard. Paste from the host with your
terminal's paste shortcut (for example `<C-S-v>`).

## Git

Available in files tracked by git.

| Key | Action |
| --- | --- |
| `]h` / `[h` | Next / previous changed hunk |
| `<leader>gp` | Preview hunk |
| `<leader>gs` | Stage hunk |
| `<leader>gr` | Reset hunk |
| `<leader>gb` | Blame the current line |

## Windows, buffers and lists

| Key | Action |
| --- | --- |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | Move to left / lower / upper / right window |
| `<C-w>v` / `<C-w>s` | Split vertically / horizontally *(built-in)* |
| `<C-w>q` | Close window *(built-in)* |
| `]b` / `[b` | Next / previous buffer *(built-in)* |
| `]q` / `[q` | Next / previous quickfix item *(built-in)* |
| `]l` / `[l` | Next / previous location list item *(built-in)* |
| `<Esc><Esc>` (terminal) | Leave terminal mode |

## Treesitter selection

| Key | Action |
| --- | --- |
| `an` / `in` (visual, operator) | Grow selection to the parent node / shrink to the child node *(built-in)* |
| `]n` / `[n` (visual) | Select next / previous node *(built-in)* |
| `]N` / `[N` (visual) | Select next / previous sibling node *(built-in)* |
