-- Treesitter parsing, highlighting, indentation, and incremental selection.
return {
  "nvim-treesitter/nvim-treesitter",
  build = ":TSUpdate",
  event = { "BufReadPost", "BufNewFile" },
  cmd = { "TSInstall", "TSUpdate" },
  config = function()
    require("nvim-treesitter.configs").setup({
      -- Add languages here as needed. Parsers are not downloaded silently.
      ensure_installed = {
        "bash",
        "c",
        "cpp",
        "css",
        "dart",
        "dockerfile",
        "gitcommit",
        "go",
        "html",
        "java",
        "javascript",
        "json",
        "kotlin",
        "lua",
        "markdown",
        "markdown_inline",
        "python",
        "regex",
        "rust",
        "scss",
        "toml",
        "tsx",
        "typescript",
        "vim",
        "vimdoc",
        "yaml",
      },
      auto_install = false,
      highlight = { enable = true },
      indent = { enable = true },
      incremental_selection = {
        enable = true,
        keymaps = {
          init_selection = "<C-space>",
          node_incremental = "<C-space>",
          scope_incremental = false,
          node_decremental = "<C-backspace>",
        },
      },
    })
  end,
}
