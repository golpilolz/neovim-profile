return {
  -- Not lazy: mason must put its bin/ on PATH at startup, and the
  -- Dockerfile runs :MasonInstall headless.
  { "mason-org/mason.nvim", lazy = false, opts = {} },
  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
    -- Every server installed through mason is enabled automatically.
    -- stylua is a formatter (conform), not wanted as an LSP too.
    opts = { automatic_enable = { exclude = { "stylua" } } },
    config = function(_, opts)
      -- Per-server overrides go here, before the servers are enabled:
      -- vim.lsp.config("intelephense", { settings = { ... } })
      require("mason-lspconfig").setup(opts)
      vim.lsp.enable(require("config.languages").servers)
    end,
  },
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = { { path = "${3rd}/luv/library", words = { "vim%.uv" } } },
    },
  },
}
