-- Single source of truth for language support. Edit these lists and rebuild
-- the image: parsers and tools are installed at build time (config.install).
-- Formatters are mapped to filetypes in plugins/format.lua.
--
-- Image size: language servers are by far the biggest part of the image
-- (intelephense alone is ~150 MB). Drop the ones you don't use.
return {
  -- nvim-treesitter parser names
  parsers = {
    "bash", "css", "diff", "dockerfile", "gitcommit", "html", "javascript",
    "json", "lua", "luadoc", "make", "markdown", "markdown_inline", "php",
    "query", "regex", "sql", "toml", "tsx", "twig", "typescript", "vim",
    "vimdoc", "xml", "yaml",
  },

  -- mason package names. Language servers installed through mason are
  -- enabled automatically by mason-lspconfig.
  tools = {
    -- language servers
    "bash-language-server",
    "dockerfile-language-server",
    "intelephense",
    "lua-language-server",
    "marksman",
    "typescript-language-server",
    "yaml-language-server",
    -- formatters
    "prettier",
    "shfmt",
    "stylua",
  },

  -- Servers NOT installed by mason, enabled explicitly. html/cssls/jsonls
  -- come from the single `vscode-langservers-extracted` npm install in the
  -- Dockerfile (/opt/lsp) instead of three duplicated mason copies.
  servers = { "html", "cssls", "jsonls" },

  -- Checked by `make check`.
  executables = {
    "node", "git", "rg", "fd",
    "vscode-html-language-server", "vscode-css-language-server", "vscode-json-language-server",
    "lua-language-server", "intelephense", "typescript-language-server", "stylua", "prettier",
  },
}
