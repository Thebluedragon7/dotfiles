-- Editor options.
--
-- These are global defaults. Filetype-specific indentation lives in
-- config/autocmds.lua so project languages can differ.
local opt = vim.opt

opt.clipboard = "unnamedplus"
opt.mouse = "a"
opt.termguicolors = true
opt.background = "dark"

-- Line numbers and cursor.
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.winborder = "rounded"

-- Search and completion.
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.hlsearch = true
opt.completeopt = "menu,menuone,noselect"
opt.pumheight = 12

-- Indentation defaults. Filetype overrides are in autocmds.lua.
opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4

-- Windows and scrolling.
opt.splitright = true
opt.splitbelow = true
opt.scrolloff = 8
opt.sidescrolloff = 8

-- Files and undo history.
opt.undofile = true
opt.backup = false
opt.writebackup = false
opt.swapfile = false

local undodir = vim.fn.stdpath("state") .. "/undo"
if vim.fn.isdirectory(undodir) == 0 then
  vim.fn.mkdir(undodir, "p")
end
opt.undodir = undodir

-- UI behavior.
opt.updatetime = 250
opt.timeoutlen = 300
opt.confirm = true
opt.title = true
opt.wrap = true
opt.linebreak = true
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
opt.showmode = false

-- Neovim's built-in netrw is replaced by nvim-tree.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
