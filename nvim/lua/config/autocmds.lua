local group = vim.api.nvim_create_augroup("profile", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Neovim already maps grn/gra/grr/gri/grt/gO/K for LSP; add the usual extras.
vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(ev)
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
    end
    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("gD", vim.lsp.buf.declaration, "Go to declaration")
    map("<leader>lh", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf }), { bufnr = ev.buf })
    end, "Toggle inlay hints")
  end,
})

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { spacing = 2 },
  float = { source = true },
})
