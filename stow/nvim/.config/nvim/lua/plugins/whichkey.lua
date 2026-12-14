-- Discoverable leader-key groups. This is deliberately one of the first
-- quality-of-life plugins for learning the configuration.
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    preset = "classic",
    delay = 300,
    spec = {
      { "<leader>b", group = "Buffers" },
      { "<leader>c", group = "Code" },
      { "<leader>f", group = "Find" },
      { "<leader>g", group = "Git" },
      { "<leader>m", group = "Markdown" },
      { "<leader>x", group = "Diagnostics" },
    },
  },
}
