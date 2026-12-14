-- Global keymaps.
--
-- Plugin-specific maps live with their plugin spec. Keep this file focused on
-- navigation, saving, search, and leader groups.
local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- Save and quit.
map("n", "<leader>w", "<cmd>write<cr>", vim.tbl_extend("force", opts, { desc = "Save buffer" }))
map("n", "<leader>q", "<cmd>quit<cr>", vim.tbl_extend("force", opts, { desc = "Quit window" }))
map("n", "<leader>Q", "<cmd>qa<cr>", vim.tbl_extend("force", opts, { desc = "Quit Neovim" }))
map("n", "<Esc>", "<cmd>nohlsearch<cr>", vim.tbl_extend("force", opts, { desc = "Clear search highlight" }))

-- Treesitter incremental selection.
map({ "n", "x" }, "<C-space>", function()
  vim.treesitter.select("parent")
end, vim.tbl_extend("force", opts, { desc = "Expand Treesitter selection" }))
map({ "n", "x" }, "<C-backspace>", function()
  vim.treesitter.select("child")
end, vim.tbl_extend("force", opts, { desc = "Shrink Treesitter selection" }))

-- Window navigation.
map("n", "<C-h>", "<C-w>h", vim.tbl_extend("force", opts, { desc = "Window left" }))
map("n", "<C-j>", "<C-w>j", vim.tbl_extend("force", opts, { desc = "Window down" }))
map("n", "<C-k>", "<C-w>k", vim.tbl_extend("force", opts, { desc = "Window up" }))
map("n", "<C-l>", "<C-w>l", vim.tbl_extend("force", opts, { desc = "Window right" }))

-- Buffers.
map("n", "<leader>bd", "<cmd>bdelete<cr>", vim.tbl_extend("force", opts, { desc = "Delete buffer" }))
map("n", "<S-l>", "<cmd>bnext<cr>", vim.tbl_extend("force", opts, { desc = "Next buffer" }))
map("n", "<S-h>", "<cmd>bprevious<cr>", vim.tbl_extend("force", opts, { desc = "Previous buffer" }))

-- File explorer and terminal.
map("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", vim.tbl_extend("force", opts, { desc = "Toggle file explorer" }))
map("n", "<leader>t", "<cmd>ToggleTerm<cr>", vim.tbl_extend("force", opts, { desc = "Toggle terminal" }))

-- Find group.
map("n", "<leader>ff", "<cmd>Telescope find_files<cr>", vim.tbl_extend("force", opts, { desc = "Find files" }))
map("n", "<leader>fg", "<cmd>Telescope live_grep<cr>", vim.tbl_extend("force", opts, { desc = "Live grep" }))
map("n", "<leader>fb", "<cmd>Telescope buffers<cr>", vim.tbl_extend("force", opts, { desc = "Find buffers" }))
map("n", "<leader>fh", "<cmd>Telescope help_tags<cr>", vim.tbl_extend("force", opts, { desc = "Help tags" }))
map("n", "<leader>fr", "<cmd>Telescope oldfiles<cr>", vim.tbl_extend("force", opts, { desc = "Recent files" }))
map("n", "<leader>fd", "<cmd>Telescope diagnostics<cr>", vim.tbl_extend("force", opts, { desc = "Diagnostics" }))

-- Diagnostics and trouble.
map("n", "<leader>cd", vim.diagnostic.open_float, vim.tbl_extend("force", opts, { desc = "Line diagnostics" }))
map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", vim.tbl_extend("force", opts, { desc = "Diagnostics list" }))
map("n", "<leader>xs", "<cmd>Trouble symbols toggle focus=false<cr>", vim.tbl_extend("force", opts, { desc = "Symbols" }))

-- Formatting. conform.nvim is lazy-loaded by this key.
map("n", "<leader>cf", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, vim.tbl_extend("force", opts, { desc = "Format buffer" }))

-- Git hunk navigation.
map("n", "]c", function()
  if vim.wo.diff then
    vim.cmd.normal({ "]c", bang = true })
  else
    require("gitsigns").next_hunk()
  end
end, vim.tbl_extend("force", opts, { desc = "Next git hunk" }))
map("n", "[c", function()
  if vim.wo.diff then
    vim.cmd.normal({ "[c", bang = true })
  else
    require("gitsigns").prev_hunk()
  end
end, vim.tbl_extend("force", opts, { desc = "Previous git hunk" }))
