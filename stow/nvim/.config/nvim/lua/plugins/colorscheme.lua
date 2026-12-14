-- Catppuccin theme and integrations.
return {
  "catppuccin/nvim",
  name = "catppuccin",
  priority = 1000,
  lazy = false,
  opts = {
    flavour = "mocha",
    integrations = {
      treesitter = true,
      telescope = true,
      gitsigns = true,
      nvim_tree = true,
      which_key = true,
      trouble = true,
      mason = true,
    },
  },
  config = function(_, opts)
    require("catppuccin").setup(opts)
    vim.cmd.colorscheme("catppuccin")
  end,
}
