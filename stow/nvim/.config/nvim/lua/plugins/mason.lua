-- Mason installs LSP servers and command-line tools into Neovim's data dir.
-- Nothing is installed automatically; use :Mason or :LspInstall.
return {
  "williamboman/mason.nvim",
  cmd = "Mason",
  build = ":MasonUpdate",
  opts = {
    ui = { border = "rounded" },
  },
}
