-- LSP client configuration. The actual vim.lsp.config / vim.lsp.enable calls
-- live in config/lsp.lua; this spec loads nvim-lspconfig's server definitions
-- and its Mason dependency at startup.
return {
  "neovim/nvim-lspconfig",
  lazy = false,
  dependencies = {
    "williamboman/mason.nvim",
    "saghen/blink.cmp",
  },
}
