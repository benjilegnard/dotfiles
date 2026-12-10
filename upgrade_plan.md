# Neovim 0.13 upgrade plan

Audit of `config/nvim` (live copy: `~/.config/nvim`) after upgrading to **Neovim 0.13.0**.
Checked against `:checkhealth`, the 0.13 `:h news` / `:h deprecated` docs and the installed plugin sources.

All plugins are already at their latest upstream commit (only `nvim-surround` is 1 commit behind its
`version = "*"` tag, which is fine). barbar, nvim-tree, dropbar and nui already handle the
`BufModifiedSet` event that 0.13 removed. So "outdated" below means **abandoned or now built into
Neovim**, not "needs `:Lazy update`".

## 0. Sync drift between dotfiles and `~/.config/nvim`

Fix this first so the repo matches what's actually running:

| File | Repo | Live |
|---|---|---|
| `lua/plugins/avante.lua` | full avante.nvim spec (ollama/claude) | `return {}` (disabled) |
| `lua/plugins/markdown-preview.lua` | `iamcco/markdown-preview.nvim` | `sammaji/markdown-preview.nvim` |
| `lua/set.lua` | no `winborder` | `vim.o.winborder = "rounded"` |
| `lazy-lock.json` | missing | present (decide whether to track it) |

- [ ] Run `sync-back.sh` (or copy by hand) once the decisions below are made.

## 1. Outdated / redundant plugins

| Plugin | Status | Action |
|---|---|---|
| `gpanders/editorconfig.nvim` | Archived; built in since 0.9 | Remove (`lua/plugins/init.lua`) |
| `tpope/vim-commentary` | Built in since 0.10 (`gc`, `gcc`) | Remove (`lua/plugins/commentary.lua`) |
| `antoinemadec/FixCursorHold.nvim` | Not needed since 0.8 | Remove from neotest deps |
| `BurntSushi/ripgrep` | This is ripgrep's Rust source, not a plugin; lazy clones it into the plugin path | Remove from telescope deps (`rg` is a system binary) |
| `rouge8/neotest-rust` | Archived | Replace with rustaceanvim's neotest adapter, or drop |
| `williamboman/mason*.nvim` | Moved to `mason-org/` (works via redirect) | Rename in `lspconfig.lua` and `debug.lua` |
| `m4xshen/hardtime.nvim` | Uses `vim.F.if_nil` (deprecated, removed in 0.15); latest upstream still does | Upstream issue, watch it |
| `sindrets/diffview.nvim` | No commits since mid-2024 | Still works; keep an eye on it |
| `garymjr/nvim-snippets` | Last commit 2024-07, and not set up (see bug 6) | Fix or replace (see §4) |

## 2. Bugs

- [ ] **`<C-space>` throws an error** — `vim.treesitter.incremental_selection` is `nil` in 0.13
  (`lua/plugins/treesitter.lua`). 0.12 added built-in visual-mode node selection: `an` / `in`
  and `]n` / `[n`. Delete the mapping.
- [ ] **Wrong lualine theme** — startup shows "Theme `catppuccin` not found". Rename to
  `theme = "catppuccin-nvim"` (`lua/plugins/lualine.lua`).
- [ ] **catppuccin `integrations.native_lsp` is ignored** — moved to a top-level
  `lsp_styles = { virtual_text = …, underlines = …, inlay_hints = … }`
  (`lua/plugins/catppuccin.lua`). Also consider `auto_integrations = true`.
- [ ] **Typo `vim.g.localmapleader`** (`init.lua`) → `vim.g.maplocalleader`.
- [ ] **Telescope `opts` are ignored** — the `config` function never calls
  `require("telescope").setup(opts)`, so the ui-select dropdown theme isn't applied.
  `require("telescope.themes")` also runs at spec-load time; make `opts` a function.
  `telescope-fzf-native` is never built (add `build = "make"`) and never loaded
  (`load_extension("fzf")`).
- [ ] **nvim-snippets does nothing** — no `opts`, so `setup()` is never called: friendly-snippets
  aren't loaded and there's no `{ name = "snippets" }` source in cmp. Add
  `opts = { friendly_snippets = true }` and the cmp source.
- [ ] **LSP `<C-k>` overrides window navigation** in every LSP buffer (`lua/plugins/lspconfig.lua`).
  Remove it; insert-mode `<C-s>` is already the default for signature help.
- [ ] **ESLint diagnostics show twice** — both the `eslint` LSP (mason) and the `eslint` linter in
  nvim-lint run. Keep one (LSP gives code actions/fix-all).
- [ ] **Rust/Zig test debugging can't work** — neotest-rust and neotest-zig use `adapter = "lldb"`,
  but no `dap.adapters.lldb` is defined; mason-nvim-dap only installs `delve`. Add `codelldb`
  to `ensure_installed` and point the adapters at `"codelldb"`.
- [ ] **Deprecated APIs**
  - `vim.diagnostic.goto_prev/next` → `vim.diagnostic.jump({ count = ∓1, float = true })`
    (or just delete: `[d` / `]d` are defaults).
  - gitsigns `undo_stage_hunk` → deprecated, `stage_hunk` now toggles.
  - gitsigns `toggle_deleted` → `preview_hunk_inline`.
  - trouble `auto_fold` is a v2 option that v3 doesn't have.

## 3. Inconsistencies

- [ ] **Redundant LSP mappings** — 0.11+ already provides `grn`, `gra`, `grr`, `gri`, `grt`, `gO`,
  `K`, `[d` / `]d`, and sets `omnifunc`. Most of the `LspAttach` block can go; `<space>gh`
  duplicates `K`.
- [ ] **Mixed `<space>` and `<leader>`** in lspconfig and neotest mappings — pick `<leader>`.
- [ ] **Two format mappings** — `grf` (LSP) and `<leader>fo` (conform). Keep conform. The
  visual-mode exit logic in `<leader>fo` is dead code because it's mapped in normal mode only
  (map it in `{ "n", "v" }` or drop the logic).
- [ ] **Gitsigns `<leader>tb` / `<leader>td`** live in the `<leader>t*` group used by nvim-tree.
  Move them under `<leader>h*`.
- [ ] **Language coverage doesn't line up**
  - Prettier missing for `typescriptreact`, `javascriptreact`, `css`, `scss`, `markdown`, `yaml`.
  - No `tsx` treesitter parser (nor `scss`, `toml`, `diff`, `gitcommit`, `regex`).
  - Python formatters configured, but no Python LSP or parser.
  - Go has dap-go + delve, but no `gopls` and no `go` parser.
- [ ] **Treesitter `main` branch gaps** — no indent
  (`vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"`) or folding
  (`vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"`), and the `FileType` autocmd has no augroup.
- [ ] **Leftovers**
  - lualine still lists the Avante filetypes while avante is disabled.
  - `.luarc.json` declares the packer-era `use` global.
  - `~/.local/share/nvim/site/pack/core` holds an abandoned `vim.pack` attempt; lazy's health
    check warns about it. Delete it.
- [ ] **nvim-lint misses the first buffer** — it's lazy-loaded on `BufReadPost` and creates its
  autocmd inside `config`, so the triggering buffer is never linted. Call `try_lint()` once at the
  end of `config`, or load on `BufReadPre`.
- [ ] `lspconfig.lua`: merging `make_client_capabilities()` is unnecessary with `vim.lsp.config`;
  `cmp_lsp.default_capabilities()` alone is enough.
- [ ] `remap.lua`: the seven `<leader>l*` terminal maps are copy-paste; factor into a helper.

## 4. Optional upgrades (0.12 / 0.13)

- [ ] **nvim-cmp → blink.cmp, or native `vim.lsp.completion`** — would drop the 5 cmp plugins and
  nvim-snippets (blink handles friendly-snippets itself).
- [x] `vim.o.winborder = "rounded"` — already set in the live `set.lua`.
- [ ] **ui2** (`require('vim._core.ui2').enable()`) could replace noice. Still experimental.
- [ ] **Built-in multicursor** — `Q` now adds cursors instead of replaying the last macro. Old
  behaviour snippet is in `:h news`.
- [ ] **lazydev.nvim** instead of hand-written `lua_ls` globals / library.
- [ ] **lazy bootstrap** has no error handling; add the `vim.v.shell_error` check from the lazy docs.
- [ ] **lazy luarocks health error** — set `rocks = { enabled = false }` in `lazy-init.lua`
  (no plugin needs luarocks).
- [ ] Consider `vim.diagnostic.config({ virtual_lines = { current_line = true } })`; note that
  in 0.13 `current_line` updates on `CursorHold`, so keep `updatetime` low (e.g. 250).

## Suggested order

1. §0 sync drift → decide avante / markdown-preview.
2. §2 bugs (each one is small and self-contained).
3. §1 removals, then `:Lazy clean` and `:Lazy restore` / `:Lazy sync`.
4. §3 cleanups.
5. §4 at leisure — the completion engine swap is the biggest change; do it on its own.
6. Re-run `:checkhealth vim.deprecated vim.lsp lazy` and `:LualineNotices`.
