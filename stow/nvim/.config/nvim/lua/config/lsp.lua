-- Language Server Protocol setup.
--
-- Neovim 0.13 uses vim.lsp.config + vim.lsp.enable. nvim-lspconfig supplies
-- the per-server defaults; Mason supplies the executables. Capabilities come
-- from blink.cmp so completion and LSP share the same client features.
local servers = {
  "lua_ls",
  "ts_ls",
  "pyright",
  "html",
  "cssls",
  "jsonls",
  "bashls",
  "yamlls",
  "dockerls",
  "rust_analyzer",
}

vim.diagnostic.config({
  virtual_text = { spacing = 4, prefix = "●" },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = { border = "rounded", source = true },
})

local blink_ok, blink = pcall(require, "blink.cmp")
vim.lsp.config("*", {
  capabilities = blink_ok and blink.get_lsp_capabilities() or nil,
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      diagnostics = { globals = { "vim" } },
      workspace = { checkThirdParty = false },
      telemetry = { enable = false },
    },
  },
})

vim.lsp.enable(servers)

-- Buffer-local maps are only added when a server actually attaches.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
  callback = function(event)
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, {
        buffer = event.buf,
        noremap = true,
        silent = true,
        desc = desc,
      })
    end

    map("n", "gd", vim.lsp.buf.definition, "Go to definition")
    map("n", "gr", vim.lsp.buf.references, "Go to references")
    map("n", "K", vim.lsp.buf.hover, "Hover documentation")
    map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    map("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("n", "<leader>ds", vim.lsp.buf.document_symbol, "Document symbols")
    map("n", "<leader>ws", vim.lsp.buf.workspace_symbol, "Workspace symbols")
    map("n", "<leader>D", vim.diagnostic.setloclist, "Buffer diagnostics")

    map("n", "]d", function()
      vim.diagnostic.jump({ count = 1 })
    end, "Next diagnostic")
    map("n", "[d", function()
      vim.diagnostic.jump({ count = -1 })
    end, "Previous diagnostic")
  end,
})

-- Mason package names differ slightly from LSP config names. This command is
-- an explicit installer; nothing is downloaded at startup.
local mason_packages = {
  "lua-language-server",
  "typescript-language-server",
  "pyright",
  "html-lsp",
  "css-lsp",
  "json-lsp",
  "bash-language-server",
  "yaml-language-server",
  "dockerfile-language-server",
  "rust-analyzer",
}

vim.api.nvim_create_user_command("LspInstall", function()
  vim.cmd("MasonInstall " .. table.concat(mason_packages, " "))
end, { desc = "Install the configured LSP servers with Mason" })
