#!/usr/bin/env lua

-- Lazy.nvim Installation
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)


-- Load Lazy.nvim Plugins
require("lazy").setup({
  -- Theme
  { "catppuccin/nvim", name = "catppuccin" },

  -- LSP and Autocompletion
  "neovim/nvim-lspconfig",
  "hrsh7th/nvim-cmp",
  "hrsh7th/cmp-nvim-lsp",
  { "onsails/lspkind.nvim" },
  "L3MON4D3/LuaSnip",

  -- File Explorer
  "nvim-tree/nvim-tree.lua",

  -- Fuzzy Finder
  "nvim-telescope/telescope.nvim",
  { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },


  -- Status Line
  "nvim-lualine/lualine.nvim",

  -- Git Integration
  "lewis6991/gitsigns.nvim",

  -- Syntax Highlighting
  "nvim-treesitter/nvim-treesitter",

  -- ToggleTerm
  { "akinsho/toggleterm.nvim", version = "*", config = true },
})

-- General Settings
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.opt.termguicolors = true

vim.opt.number = true
vim.opt.mouse = "a"
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.cmd("syntax enable")

-- Keybindings
vim.g.mapleader = " "
local keymap = vim.keymap.set
keymap("n", "<leader>e", ":NvimTreeToggle<CR>", { desc = "Toggle File Explorer" })
keymap("n", "<leader>ff", ":Telescope find_files<CR>", { desc = "Find Files" })
keymap("n", "<leader>fg", ":Telescope live_grep<CR>", { desc = "Live Grep" })
keymap("n", "<leader>w", ":w<CR>", { desc = "Save File" })
keymap("n", "<leader>q", ":q<CR>", { desc = "Quit Neovim" })

-- Colorscheme
require("catppuccin").setup({
  flavour = "mocha", -- 'mocha', 'latte', 'frappe', 'macchiato'
  integrations = {
    treesitter = true,   -- Enable Treesitter highlighting
    cmp = true,          -- Enable nvim-cmp support
    telescope = true,    -- Enable telescope support
    gitsigns = true,     -- Enable gitsigns support
  },
})

vim.cmd.colorscheme("catppuccin")

-- Lualine Setup (Status Line)
require("lualine").setup({
  options = {
    theme = "catppuccin",
    section_separators = "",
    component_separators = "",
  },
})

-- Nvim-tree Setup (File Explorer)
require("nvim-tree").setup()

-- Telescope Setup (Fuzzy Finder)
require('telescope').setup({
  extensions = {
    fzf = {
      fuzzy = true,                   -- Enable fuzzy matching
      override_generic_sorter = true, -- Override the generic sorter
      override_file_sorter = true,    -- Override the file sorter
      case_mode = "smart_case",       -- Use smart case for searching
    },
  },
})
require('telescope').load_extension('fzf')


-- Treesitter Setup (Syntax Highlighting)
require("nvim-treesitter.configs").setup({
  ensure_installed = { "lua", "javascript", "typescript", "python", "html", "css" },
  highlight = { enable = true },
})

-- LSP Configuration
local lspconfig = require("lspconfig")
lspconfig.ts_ls.setup({})
lspconfig.pyright.setup({})
lspconfig.html.setup({})
lspconfig.cssls.setup({})

-- Autocompletion with nvim-cmp
local cmp = require("cmp")
local lspkind = require("lspkind")
cmp.setup({
  mapping = cmp.mapping.preset.insert({
    ["<Tab>"] = cmp.mapping.select_next_item(),
    ["<S-Tab>"] = cmp.mapping.select_prev_item(),
  }),
  sources = cmp.config.sources({
    { name = "nvim_lsp" },
  }),
  formatting = {
    format = lspkind.cmp_format({ mode = "symbol_text", maxwidth = 50 }),
  },
})

-- Git Signs
require("gitsigns").setup()

-- ToggleTerm
require("toggleterm").setup()
keymap("n", "<leader>t", ":ToggleTerm<CR>", { desc = "Open Terminal" })
