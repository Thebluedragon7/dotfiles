-- Formatting with project-local Biome or Oxfmt, plus LSP fallback.
--
-- Biome and Oxfmt are selected from the project configuration so a project's
-- own toolchain wins. conform's built-in formatters resolve node_modules/.bin
-- before falling back to a global executable.
return {
  "stevearc/conform.nvim",
  event = { "BufWritePre" },
  cmd = { "ConformInfo" },
  keys = {
    {
      "<leader>cf",
      function()
        require("conform").format({ async = true, lsp_format = "fallback" })
      end,
      mode = { "n", "v" },
      desc = "Format buffer",
    },
  },
  opts = function()
    local function has_file(root, names)
      for _, name in ipairs(names) do
        if vim.fn.filereadable(root .. "/" .. name) == 1 then
          return true
        end
      end
      return false
    end

    local function root_for(bufnr)
      return vim.fs.root(bufnr, {
        "biome.json",
        "biome.jsonc",
        ".oxfmtrc.json",
        ".oxfmtrc.jsonc",
        "oxfmt.config.ts",
        "oxfmt.config.mts",
        "package.json",
      })
    end

    local function javascript_formatter(bufnr)
      local root = root_for(bufnr)

      if root then
        if has_file(root, { ".oxfmtrc.json", ".oxfmtrc.jsonc", "oxfmt.config.ts", "oxfmt.config.mts" }) then
          return { "oxfmt" }
        end
        if has_file(root, { "biome.json", "biome.jsonc" }) then
          return { "biome" }
        end
      end

      local conform = require("conform")
      if conform.get_formatter_info("oxfmt", bufnr).available then
        return { "oxfmt" }
      end
      if conform.get_formatter_info("biome", bufnr).available then
        return { "biome" }
      end
      return {}
    end

    return {
      formatters_by_ft = {
        lua = { "stylua" },
        python = { "ruff_format" },
        rust = { "rustfmt" },
        go = { "gofmt" },
        sh = { "shfmt" },
        javascript = javascript_formatter,
        javascriptreact = javascript_formatter,
        typescript = javascript_formatter,
        typescriptreact = javascript_formatter,
        json = javascript_formatter,
        jsonc = javascript_formatter,
        css = { "biome" },
        scss = { "biome" },
        html = { "biome" },
      },
      default_format_opts = {
        lsp_format = "fallback",
      },
      format_on_save = {
        timeout_ms = 500,
        lsp_format = "fallback",
      },
      notify_on_error = true,
      notify_no_formatters = false,
    }
  end,
  init = function()
    vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
  end,
}
