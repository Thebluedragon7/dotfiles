-- Floating terminal.
return {
  "akinsho/toggleterm.nvim",
  version = "*",
  cmd = { "ToggleTerm" },
  opts = {
    direction = "float",
    shade_terminals = false,
    persist_size = true,
    close_on_exit = true,
    start_in_insert = true,
  },
}
