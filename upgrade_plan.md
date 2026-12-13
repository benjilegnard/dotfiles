# Neovim 0.13 upgrade plan

Audit of `config/nvim` (live copy: `~/.config/nvim`) after upgrading to **Neovim 0.13.0**.
Checked against `:checkhealth`, the 0.13 `:h news` / `:h deprecated` docs and the installed plugin sources.

All plugins are already at their latest upstream commit (only `nvim-surround` is 1 commit behind its
`version = "*"` tag, which is fine). barbar, nvim-tree, dropbar and nui already handle the
`BufModifiedSet` event that 0.13 removed. So "outdated" below means **abandoned or now built into
Neovim**, not "needs `:Lazy update`".

## 1. Outdated / redundant plugins

| Plugin | Status | Action |
|---|---|---|
| `yetone/avante.nvim` | Not used | **Done**: removed, plugins cleaned |
| `tpope/vim-commentary` | Built in since 0.10 (`gc`, `gcc`) | **Done**: removed, plugin cleaned |
| `kopecmaciej/vi-mongo.nvim` | Not used | **Done**: removed (spec, plugin folder, lockfile entry) |
| `garymjr/nvim-snippets` | Last commit 2024-07 | **Removed**: replaced by blink.cmp's snippets source (see §4) |
| `rouge8/neotest-rust` | Archived; works again since `cargo-nextest` is installed | Open: replace with rustaceanvim's neotest adapter, or drop |
| `m4xshen/hardtime.nvim` | Uses `vim.F.if_nil` (deprecated, removed in 0.15); still there in `721a75b` (2026-10-02) | Open: upstream issue, watch it |
| `Bekaboo/dropbar.nvim` | Uses `vim.F.npcall` (deprecated, removed in 0.15) in `sources/treesitter.lua` and `sources/path.lua`; still there in 14.3.0 (2026-11-29) | Open: upstream issue, watch it |
| `sindrets/diffview.nvim` | No commits since mid-2024 | Open: still works, keep an eye on it |

## 2. Bugs

- [x] **`<C-space>` treesitter mapping** (`lua/plugins/treesitter.lua`) — removed. 0.12 has built-in
  visual-mode node selection: `an` / `in` and `]n` / `[n` / `]N` / `[N`.
- [x] **catppuccin `integrations.native_lsp` is ignored** — removed; `auto_integrations = true`.
- [x] **Typo `vim.g.localmapleader`** (`init.lua`) → `vim.g.maplocalleader`.
- [x] **Telescope `opts` are ignored** — `setup(opts)` is called, `opts` is a function,
  `telescope-fzf-native` is built (`build = "make"`) and loaded.
- [x] **nvim-snippets does nothing** — `opts = { friendly_snippets = true }`, `snippets` cmp source,
  loaded on `InsertEnter`; custom `<Tab>` maps dropped (Neovim's defaults handle snippet jumps).
- [x] **LSP `<C-k>` overrides window navigation** — removed; insert-mode `<C-s>` is the default.
- [x] **neotest-jest fails on whole-file runs** (E5560) — its jest config lookup calls `vim.fn.glob()`
  inside an async task (upstream bug, still present in `0e7979d`). Replaced through the
  `jestConfigFile` option with a `vim.fs.root` / `vim.uv` lookup (`lua/plugins/neotest.lua`).
  Remove the override once upstream fixes `util.root_pattern`.
- [x] **Rust/Zig test debugging can't work** — adapters point at `codelldb`, installed by
  mason-nvim-dap. neotest-zig always sends `command source ~/.lldbinit`, which makes codelldb abort
  when the file is missing; a `dap.listeners.on_config` hook in `debug.lua` drops it.
- [x] **Deprecated APIs**
  - `vim.diagnostic.goto_prev/next` → `vim.diagnostic.jump({ count = ∓1, float = true })`
    (kept the `[d` / `]d` overrides for `float = true`).
  - gitsigns `undo_stage_hunk` → removed `<leader>hu`; `<leader>hs` on a staged hunk unstages it.
  - gitsigns `toggle_deleted` → removed `<leader>td`, added `<leader>hi` (`preview_hunk_inline`).
  - trouble `auto_fold` removed (v2 option, v3 doesn't have it).
- [x] **shellcheck diagnostics show twice** in `sh` / `bash` buffers — `bashls` runs shellcheck
  itself; removed `sh` / `bash` from nvim-lint (kept `zsh`, which bashls doesn't handle).
- [x] **ESLint diagnostics show twice**: removed eslint from nvim-lint (it only runs oxlint for
  js/ts now, when the project has an oxlint config); the eslint LSP is the only ESLint source and
  keeps all code actions. Also set the eslint LSP `workingDirectory = { mode = "location" }`: with
  lspconfig's default `"auto"`, ESLint ran from the nearest `package.json` and failed with
  "Parsing error: Cannot read file" in monorepos whose root flat config uses root-relative paths.

## 3. Inconsistencies

- [x] **Redundant LSP mappings** — the 0.11+ defaults (`grn`, `gra`, `grr`, `gri`, `grt`, `grx`,
  `gO`, `K`, `omnifunc`) are no longer redefined; their which-key labels live in `which-key.lua`.
  Kept `gd`, `gD` and `<leader>cw*` (no built-in default).
- [x] **Mixed `<space>` and `<leader>`** — everything uses `<leader>`.
- [x] **Two format mappings** — `grf` removed; formatting is `<leader>cf` (conform, normal + visual).
- [x] **Python** — not used: removed the conform Python formatters (`isort`, `black`); no Python
  parser or LSP planned.
- [x] **Gitsigns `<leader>tb`** — moved to `<leader>hB` (also `<leader>ub`).
- [x] **Leftovers**
  - avante filetypes removed from `lualine.lua`.
  - `.luarc.json`: dropped the packer-era `use` global; added `runtime.version = "LuaJIT"` and
    `$VIMRUNTIME` as workspace library.
  - `~/.local/share/nvim/site/pack/core` was recreated on every start by catppuccin's
    `auto_integrations` (it calls `vim.pack.get()`, which creates the folder). `catppuccin.lua` now
    hides `vim.pack.get` during setup; folder deleted, lazy's health check no longer sees it.
- [x] `remap.lua`: the seven `<leader>l*` terminal maps are factored into a helper.
- [x] **which-key layout** — group names (and icons for `r`, `t`, `x`, `q`) for every `<leader>`
  prefix, buffer list in `<leader>b`, new keys: `<leader>g*` (neogit / diffview / telescope git),
  `<leader>b*` (barbar), `-` (oil), `<leader>rc` / `<leader>rC` (coverage).
- [x] **`<leader>` regrouping** — `c` Code (`cf` format, `cd` line diagnostics, `cw*` LSP workspace,
  `cs` / `cl` Trouble), `u` Toggles (`uu` undotree, `ub` blame, `uh` inlay hints, `ul` virtual lines,
  `uk` showkeys, `uw` wrap, `us` spell), `q` Session / quit (`qs` `ql` `qd` `qq`), `w` = `<C-w>`
  proxy, `d` Debug (`db` `dB` `dc` `di` `do` `dO` `du` `dr` `dt`), more `<leader>f` / `<leader>r`
  keys. Removed `<leader>e`, `<leader>q` (loclist), `<leader>u`, `<leader>S*`.
- [x] **nvim-lint misses the first buffer** — now loaded on `BufReadPre` / `BufNewFile`, so its
  `BufReadPost` autocmd exists before the first buffer is read.
- [x] **Linters installed through Mason** — `shellcheck`, `jsonlint`, `yamllint`, `ansible-lint`, `markdownlint`
  (used by nvim-lint) are installed on startup when missing (`mason_tools` in `lspconfig.lua`).
- [x] **Treesitter folding**: the treesitter FileType autocmd sets `foldmethod = "expr"` and
  `foldexpr = "v:lua.vim.treesitter.foldexpr()"` on the window (`vim.wo[0][0]`, so buffers without
  a parser keep `manual`); `set.lua` sets `foldlevel` / `foldlevelstart = 99` (files open unfolded).
- [x] `lspconfig.lua`: dropped the `make_client_capabilities()` merge; `vim.lsp.config("*")` only
  passes the completion capabilities (now `blink.cmp.get_lsp_capabilities({}, false)`; neovim merges
  them over the defaults, `client.lua:459`).
- [x] **Language coverage lines up**
  - conform: key `md` renamed to `markdown`. Filetypes listed in `formatting_on_demand`
    (markdown) are only formatted with `<leader>cf`, never on save. Slide separators that survive
    prettier: `reveal-slides-format.md`.
  - Prettier added for `typescriptreact`, `javascriptreact`, `css`, `scss`, `yaml`.
  - Treesitter parsers added: `tsx`, `diff`, `gitcommit`, `regex`.
  - `gopls` added to mason-lspconfig `ensure_installed`.

## 4. Optional upgrades (0.12 / 0.13)

- [x] `vim.o.winborder = "rounded"` — set in `set.lua`.
- [x] **Virtual lines by default**: `set.lua` sets `virtual_lines = { current_line = true }` and
  `virtual_text = { current_line = false }` (full message under the cursor line, short text on the
  others, no duplicate), and `updatetime = 250` (`current_line` updates on `CursorHold`).
  `<leader>ul` switches to virtual text only and back.
- [x] **lazy bootstrap error handling**: `lazy-init.lua` checks `vim.v.shell_error` after the
  clone (lazy docs pattern); on failure it shows the git output and exits.
- [x] **lazy luarocks health error**: `rocks = { enabled = false }` in `lazy-init.lua` (lazy's
  own health check says no plugin needs luarocks); `:checkhealth lazy` is all green.
- [x] **Built-in multicursor**: kept the 0.13 defaults (`Q` / `{Visual}Q` / `zq{motion}` place
  cursors, `<C-l>` clears them). The `<C-h/j/k/l>` window mappings were removed (`<C-w>` is used
  instead), so `<C-l>` is free again. If the old `Q` (replay last macro) is missed, the snippet
  is in `:h news` (`news.txt:82`).
- [x] **nvim-cmp → blink.cmp**: `plugins/blink.lua` (`version = "1.*"`, prebuilt Rust fuzzy
  matcher). Dropped nvim-cmp, cmp-nvim-lsp, cmp-buffer, cmp-path, cmp-cmdline and nvim-snippets.
  Same sources (lsp, path, snippets with friendly-snippets, buffer), `enter` keymap preset
  (+ `<C-d>` docs up), cmdline menu shown while typing, test-library items still sorted last.

## What's left, suggested order

1. §1: decide on neotest-rust (rustaceanvim or drop); watch hardtime, dropbar and diffview.
2. Before moving to Neovim 0.15: re-run `:checkhealth vim.deprecated`, hardtime and dropbar
   must be fixed upstream (or replaced) by then.

Last checks (2026-12-13): `vim.deprecated` only reports hardtime and dropbar; `vim.lsp` only
"Unknown filetype" warnings from the default server configs (harmless); `lazy` all OK;
lualine has no notices (`:LualineNotices` only exists when there are some).
