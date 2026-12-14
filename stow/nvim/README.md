# Neovim configuration

This is a modular Neovim 0.13 configuration. The goal is a readable setup that
is easy to extend and learn from, not a frozen distribution.

## Layout

```text
init.lua                  leader keys and module order
lua/config/options.lua    global editor options
lua/config/keymaps.lua    global keymaps and leader groups
lua/config/autocmds.lua   filetype behavior and small automations
lua/config/lazy.lua       lazy.nvim bootstrap and plugin import
lua/config/lsp.lua        native LSP setup, diagnostics, LSP keymaps
lua/plugins/*.lua         one plugin spec per file
```

`init.lua` is deliberately small. If you want to understand startup, read it
top to bottom; each `require` leads to one focused module.

## Plugin manager

Plugins are managed by `lazy.nvim`. The lockfile is `lazy-lock.json`.

Useful commands:

```vim
:Lazy          " plugin dashboard
:Lazy sync     " install/update/clean plugins and write the lockfile
:Lazy update   " update plugins
:Lazy health   " diagnose lazy.nvim
```

Plugin specs live in `lua/plugins/`. To add a plugin, create a new file whose
name describes the concern, for example:

```lua
-- lua/plugins/comment.lua
return {
  "numToStr/Comment.nvim",
  event = { "BufReadPre", "BufNewFile" },
  opts = {},
}
```

The `opts` table is passed to `require("plugin").setup(opts)` by lazy.nvim.
Use `config = function(_, opts) ... end` when a plugin needs imperative setup.

## Options and keymaps

Global options are in `config/options.lua`; filetype-specific indentation is in
`config/autocmds.lua`. Leader is `<Space>`.

| Key | Action |
|---|---|
| `<leader>w` | Save buffer |
| `<leader>q` | Quit window |
| `<leader>Q` | Quit Neovim |
| `<leader>e` | Toggle file explorer |
| `<leader>t` | Toggle floating terminal |
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `<leader>fb` | Find buffers |
| `<leader>fh` | Help tags |
| `<leader>fr` | Recent files |
| `<leader>fd` | Diagnostics |
| `<leader>cf` | Format buffer |
| `<leader>mp` | Toggle Markdown rendering |
| `<leader>mP` | Markdown preview in a side buffer |
| `<leader>xx` | Diagnostics list |
| `<leader>xs` | Symbols |
| `<leader>cd` | Line diagnostic float |
| `gd` / `gr` / `K` | Definition / references / hover (when LSP attaches) |
| `<leader>rn` / `<leader>ca` | Rename / code action |
| `[d` / `]d` | Previous / next diagnostic |
| `]c` / `[c` | Next / previous git hunk |
| `<leader>gs/gr/gp/gb` | Stage / reset / preview / blame hunk |
| `<C-h/j/k/l>` | Move between windows |
| `<C-space>` / `<C-backspace>` | Expand / shrink Treesitter selection |

Press `<Space>` and pause to see the `which-key` groups.

## Language servers

LSP uses Neovim's native `vim.lsp.config` and `vim.lsp.enable`, with server
definitions from `nvim-lspconfig`. `blink.cmp` supplies the client
capabilities.

Install the configured servers explicitly:

```vim
:LspInstall
```

or open the Mason UI:

```vim
:Mason
```

Configured servers:

```text
lua_ls ts_ls pyright html cssls jsonls bashls yamlls dockerls
rust_analyzer
```

Mason is not run automatically at startup. If a server is missing, the LSP
client simply does not start for that filetype. Check status with:

```vim
:checkhealth lsp
:LspInfo
```

To add a server:

1. Add its `nvim-lspconfig` name to the `servers` list in `config/lsp.lua`.
2. Add its Mason package name to `mason_packages` (or use `:Mason`).
3. Run `:LspInstall` or install it from Mason.

## Completion

`blink.cmp` is the completion engine. It provides LSP, path, snippet, and
buffer sources, plus signature help and ghost text. The default keymap preset
uses:

- `<C-Space>`: show completion or documentation
- `<C-n>` / `<C-p>`: next / previous item
- `<C-y>`: accept
- `<C-e>`: hide
- `<C-k>`: signature help
- `<Tab>` / `<S-Tab>`: snippet navigation

## Treesitter

Treesitter provides parsing, highlighting, indentation, and incremental
selection. This config uses nvim-treesitter's `main` branch, which targets
Neovim 0.12+ and only manages parsers and queries; the features themselves use
Neovim's built-in `vim.treesitter` API.

The parser list is in `plugins/treesitter.lua`. Missing parsers are installed
asynchronously when the plugin loads, and parsers live in
`~/.local/share/nvim/site`. Add a language to the list and run
`:TSInstall <language>` to install it immediately, or `:TSUpdate` to update
installed parsers. The `tree-sitter` CLI (0.26.1 or newer) must be on `PATH`
for `:TSInstall` and `:TSUpdate`.

Incremental selection is mapped to `<C-space>` (expand) and `<C-backspace>`
(shrink).

## Markdown preview

Markdown is rendered inside the buffer by `render-markdown.nvim`:

```vim
<leader>mp        " toggle rendered/raw Markdown
<leader>mP        " rendered preview in a side buffer
:RenderMarkdown toggle
:RenderMarkdown preview
```

Telescope's preview pane is still raw text; open the file first, then use the
Markdown keymaps. Image pixels, Mermaid diagrams, and LaTeX are not rendered by
this plugin. Use Glow in kitty or a browser preview for images; render Mermaid
to PNG before embedding it.

## Formatting

`conform.nvim` runs a project-local Biome or Oxfmt when the project config
indicates one, otherwise it falls back to LSP formatting. This keeps each
repository's own formatting rules authoritative.

Supported formatter mappings:

- Lua: `stylua`
- Python: `ruff_format`
- Rust: `rustfmt`
- Go: `gofmt`
- Shell: `shfmt`
- JS/TS/JSX/TSX/JSON: project-local `oxfmt` or `biome`
- CSS/SCSS/HTML: `biome`

Useful commands:

```vim
:ConformInfo
:LspInstall
```

Formatting runs on save with a 500 ms timeout. Use `<leader>cf` to format
manually. If a project has neither a formatter nor an LSP formatter, conform
does nothing; this is intentional.

## Diagnostics and Git

Diagnostics use floating windows, signs, underlines, and virtual text.
Trouble provides a navigable list. Gitsigns provides hunk navigation and
staging without leaving Neovim.

## Learning path

1. Read `init.lua` and follow each `require`.
2. Open `:Lazy` and inspect one plugin at a time.
3. Use `:help` on commands and options; for example `:help lsp`,
   `:help vim.lsp.config`, `:help blink-cmp`.
4. Change one module, restart Neovim, and verify.
5. Keep `lazy-lock.json` committed when plugin versions change.

## Troubleshooting

- `:checkhealth` for general health.
- `:checkhealth lsp` for language servers.
- `:Lazy health` for plugin manager issues.
- `:ConformInfo` for formatter resolution.
- `:Mason` to inspect installed tools.
- `:messages` for startup errors.

No package installation or Stow deployment is automated by this directory.
