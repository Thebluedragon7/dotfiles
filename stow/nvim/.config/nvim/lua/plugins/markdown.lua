-- Markdown rendering inside Neovim.
--
-- render-markdown.nvim renders headings, code blocks, tables, callouts,
-- checkboxes, links, and other structural Markdown directly in the buffer.
-- It does not render image pixels; use Glow in kitty or a browser preview for
-- images and external diagrams.
return {
  "MeanderingProgrammer/render-markdown.nvim",
  ft = { "markdown" },
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons",
  },
  opts = {
    completions = { lsp = { enabled = true } },
  },
  keys = {
    {
      "<leader>mp",
      "<cmd>RenderMarkdown toggle<cr>",
      ft = "markdown",
      desc = "Toggle Markdown rendering",
    },
    {
      "<leader>mP",
      "<cmd>RenderMarkdown preview<cr>",
      ft = "markdown",
      desc = "Markdown preview in side buffer",
    },
  },
}
