-- Statusline.
return {
  "nvim-lualine/lualine.nvim",
  event = "VeryLazy",
  opts = {
    options = {
      theme = "catppuccin-nvim",
      section_separators = "",
      component_separators = "|",
      globalstatus = true,
    },
  },
}
