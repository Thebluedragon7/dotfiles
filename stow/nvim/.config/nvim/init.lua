-- Neovim entry point.
--
-- Keep this file intentionally small: set the leaders, then load focused
-- modules from lua/config/. Plugin specs live under lua/plugins/.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.lazy")
require("config.keymaps")
require("config.autocmds")
require("config.lsp")
