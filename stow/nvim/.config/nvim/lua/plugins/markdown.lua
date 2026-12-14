-- Markdown rendering inside Neovim.
--
-- render-markdown.nvim renders headings, code blocks, tables, callouts,
-- checkboxes, links, and other structural Markdown directly in the buffer.
-- It does not render image pixels; use Glow in kitty or a browser preview for
-- images and external diagrams.
return {
  "MeanderingProgrammer/render-markdown.nvim",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons",
  },
  opts = {
    completions = { lsp = { enabled = true } },
  },
  config = function()
    local map = vim.keymap.set

    local function set_maps(buf)
      map("n", "<leader>mp", "<cmd>RenderMarkdown toggle<cr>", {
        buffer = buf,
        desc = "Toggle Markdown rendering",
      })
      map("n", "<leader>mP", "<cmd>RenderMarkdown preview<cr>", {
        buffer = buf,
        desc = "Markdown preview in side buffer",
      })
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("render_markdown_maps", { clear = true }),
      pattern = "markdown",
      callback = function(args)
        set_maps(args.buf)
      end,
    })
  end,
}
