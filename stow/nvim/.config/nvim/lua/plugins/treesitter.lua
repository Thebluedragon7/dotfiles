-- Treesitter parsers and queries.
--
-- nvim-treesitter's main branch targets Neovim 0.12+ and only manages parsers
-- and queries. Highlighting, indentation, and incremental selection use
-- Neovim's built-in vim.treesitter API.
local parsers = {
  "bash",
  "c",
  "cpp",
  "css",
  "dart",
  "dockerfile",
  "gitcommit",
  "go",
  "html",
  "java",
  "javascript",
  "json",
  "kotlin",
  "lua",
  "markdown",
  "markdown_inline",
  "python",
  "regex",
  "rust",
  "scss",
  "toml",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "yaml",
}

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    -- Installing missing parsers is asynchronous and a no-op when complete.
    require("nvim-treesitter").install(parsers)

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("treesitter", { clear = true }),
      callback = function(args)
        if not pcall(vim.treesitter.start, args.buf) then
          return
        end

        local ft = vim.bo[args.buf].filetype
        local lang = vim.treesitter.language.get_lang(ft) or ft
        local ok, query = pcall(vim.treesitter.query.get, lang, "indents")
        if ok and query then
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
