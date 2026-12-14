# Neovim config

Plugins are managed with [pack.nvim](https://github.com/igmrrf/pack.nvim) on top of Neovim's native
`vim.pack`, one spec per file in `lua/plugins/`. Shared libraries are declared in
`lua/plugins/libs.lua`. `<leader>` is `<Space>`.

## Plugins

| Plugin                                                                                   | Description                                                                | Config                                                   |
| ---------------------------------------------------------------------------------------- | -------------------------------------------------------------------------- | -------------------------------------------------------- |
| [pack.nvim](https://github.com/igmrrf/pack.nvim)                                         | Plugin manager: UI and lazy loading on top of the native `vim.pack`        | [pack-init.lua](lua/pack-init.lua)                       |
| [barbar.nvim](https://github.com/romgrk/barbar.nvim)                                     | Tabline listing open buffers, with pick / pin / close                      | [barbar.lua](lua/plugins/barbar.lua)                     |
| [blink.cmp](https://github.com/saghen/blink.cmp)                                         | Completion engine (LSP, path, snippets, buffer and cmdline sources)        | [blink.lua](lua/plugins/blink.lua)                       |
| [friendly-snippets](https://github.com/rafamadriz/friendly-snippets)                     | Collection of VSCode-style snippets used by blink.cmp                      | -                                                        |
| [catppuccin](https://github.com/catppuccin/nvim)                                         | Colorscheme (mocha flavour, transparent background)                        | [catppuccin.lua](lua/plugins/catppuccin.lua)             |
| [conform.nvim](https://github.com/stevearc/conform.nvim)                                 | Formatter runner (prettierd, stylua, rustfmt, oxfmt...), formats on save   | [conform.lua](lua/plugins/conform.lua)                   |
| [nvim-lint](https://github.com/mfussenegger/nvim-lint)                                   | Asynchronous linter runner (oxlint, shellcheck, markdownlint, yamllint...) | [lint.lua](lua/plugins/lint.lua)                         |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)                               | Default configurations for language servers                                | [lspconfig.lua](lua/plugins/lspconfig.lua)               |
| [mason.nvim](https://github.com/mason-org/mason.nvim)                                    | Installer for LSP servers, debug adapters, linters and formatters          | -                                                        |
| [mason-lspconfig.nvim](https://github.com/mason-org/mason-lspconfig.nvim)                | Installs and enables LSP servers through mason                             | -                                                        |
| [SchemaStore.nvim](https://github.com/b0o/SchemaStore.nvim)                              | JSON / YAML schemas for jsonls and yamlls                                  | -                                                        |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)                    | Treesitter parsers installer, highlighting, indentation and folding        | [treesitter.lua](lua/plugins/treesitter.lua)             |
| [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim)                       | Fuzzy finder (files, grep, buffers, git, diagnostics...)                   | [telescope.lua](lua/plugins/telescope.lua)               |
| [telescope-fzf-native.nvim](https://github.com/nvim-telescope/telescope-fzf-native.nvim) | Native fzf sorter for telescope                                            | [libs.lua](lua/plugins/libs.lua)                         |
| [telescope-ui-select.nvim](https://github.com/nvim-telescope/telescope-ui-select.nvim)   | Uses telescope for `vim.ui.select` (code actions, etc.)                    | -                                                        |
| [which-key.nvim](https://github.com/folke/which-key.nvim)                                | Popup showing available keybindings, grouped                               | [which-key.lua](lua/plugins/which-key.lua)               |
| [flash.nvim](https://github.com/folke/flash.nvim)                                        | Jump anywhere with search labels, treesitter selections                    | [flash.lua](lua/plugins/flash.lua)                       |
| [nvim-surround](https://github.com/kylechui/nvim-surround)                               | Add / change / delete surrounding pairs (quotes, brackets, tags...)        | [surround.lua](lua/plugins/surround.lua)                 |
| [hardtime.nvim](https://github.com/m4xshen/hardtime.nvim)                                | Hints to break bad vim habits (repeated `hjkl`, etc.)                      | [hardtime.lua](lua/plugins/hardtime.lua)                 |
| [neoscroll.nvim](https://github.com/karb94/neoscroll.nvim)                               | Smooth scrolling                                                           | [neoscroll.lua](lua/plugins/neoscroll.lua)               |
| [noice.nvim](https://github.com/folke/noice.nvim)                                        | Replaces the UI for messages, cmdline and popupmenu                        | [noice.lua](lua/plugins/noice.lua)                       |
| [nui.nvim](https://github.com/MunifTanjim/nui.nvim)                                      | UI component library (used by noice and hardtime)                          | [libs.lua](lua/plugins/libs.lua)                         |
| [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim)                             | Statusline                                                                 | [lualine.lua](lua/plugins/lualine.lua)                   |
| [dropbar.nvim](https://github.com/Bekaboo/dropbar.nvim)                                  | VSCode-like breadcrumbs in the winbar                                      | [dropbar.lua](lua/plugins/dropbar.lua)                   |
| [dashboard-nvim](https://github.com/nvimdev/dashboard-nvim)                              | Start screen with shortcuts                                                | [dashboard.lua](lua/plugins/dashboard.lua)               |
| [nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons)                      | File type icons                                                            | [libs.lua](lua/plugins/libs.lua)                         |
| [nvim-tree.lua](https://github.com/nvim-tree/nvim-tree.lua)                              | File explorer tree (floating window)                                       | [nvim-tree.lua](lua/plugins/nvim-tree.lua)               |
| [oil.nvim](https://github.com/stevearc/oil.nvim)                                         | Edit the file system like a buffer                                         | [oil.lua](lua/plugins/oil.lua)                           |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim)                              | Git signs in the gutter, hunk actions, line blame                          | [gitsigns.lua](lua/plugins/gitsigns.lua)                 |
| [diffview.nvim](https://github.com/sindrets/diffview.nvim)                               | Git diff and file history views                                            | [diffview.lua](lua/plugins/diffview.lua)                 |
| [trouble.nvim](https://github.com/folke/trouble.nvim)                                    | Lists for diagnostics, symbols, LSP references, quickfix and location list | [trouble.lua](lua/plugins/trouble.lua)                   |
| [nvim-dap](https://github.com/mfussenegger/nvim-dap)                                     | Debug Adapter Protocol client                                              | [debug.lua](lua/plugins/debug.lua)                       |
| [nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui)                                   | UI for nvim-dap (scopes, breakpoints, stacks, REPL...)                     | -                                                        |
| [mason-nvim-dap.nvim](https://github.com/jay-babu/mason-nvim-dap.nvim)                   | Installs and configures debug adapters through mason                       | -                                                        |
| [nvim-dap-go](https://github.com/leoluz/nvim-dap-go)                                     | Go debugging configuration (delve)                                         | -                                                        |
| [neotest](https://github.com/nvim-neotest/neotest)                                       | Test runner framework                                                      | [neotest.lua](lua/plugins/neotest.lua)                   |
| [neotest-jest](https://github.com/nvim-neotest/neotest-jest)                             | Jest adapter for neotest                                                   | -                                                        |
| [neotest-vitest](https://github.com/marilari88/neotest-vitest)                           | Vitest adapter for neotest                                                 | -                                                        |
| [neotest-rust](https://github.com/rouge8/neotest-rust)                                   | Rust (cargo-nextest) adapter for neotest                                   | -                                                        |
| [neotest-zig](https://github.com/lawrence-laz/neotest-zig)                               | Zig adapter for neotest                                                    | -                                                        |
| [nvim-nio](https://github.com/nvim-neotest/nvim-nio)                                     | Async IO library (used by neotest and nvim-dap-ui)                         | [libs.lua](lua/plugins/libs.lua)                         |
| [plenary.nvim](https://github.com/nvim-lua/plenary.nvim)                                 | Lua utility library (used by telescope and neotest)                        | [libs.lua](lua/plugins/libs.lua)                         |
| [nvim-coverage](https://github.com/andythigpen/nvim-coverage)                            | Displays test coverage in the sign column                                  | [coverage.lua](lua/plugins/coverage.lua)                 |
| [undotree](https://github.com/mbbill/undotree)                                           | Undo history visualizer                                                    | [undotree.lua](lua/plugins/undotree.lua)                 |
| [persistence.nvim](https://github.com/folke/persistence.nvim)                            | Automatic session saving / restoring                                       | [persistence.lua](lua/plugins/persistence.lua)           |
| [render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim)     | Renders markdown inside the buffer                                         | [render-markdown.lua](lua/plugins/render-markdown.lua)   |
| [markdown-preview.nvim](https://github.com/sammaji/markdown-preview.nvim)                | Live markdown preview in the browser                                       | [markdown-preview.lua](lua/plugins/markdown-preview.lua) |
| [showkeys](https://github.com/nvzone/showkeys)                                           | Shows pressed keys on screen (for streaming)                               | [showkeys.lua](lua/plugins/showkeys.lua)                 |

## Mappings

Groups follow the which-key spec (`lua/plugins/which-key.lua`). Mode is `n` (normal) unless
stated otherwise.

### `<leader>b` Buffers

| Keys           | Mode | Description                                 |
| -------------- | ---- | ------------------------------------------- |
| `<leader>bp`   | n    | Pick buffer                                 |
| `<leader>bc`   | n    | Close buffer                                |
| `<leader>bo`   | n    | Close other buffers (except pinned)         |
| `<leader>bP`   | n    | Pin / unpin buffer                          |
| `<leader>b0-9` | n    | Go to listed buffer (which-key buffer list) |

### `<leader>c` Code

| Keys          | Mode | Description                            |
| ------------- | ---- | -------------------------------------- |
| `<leader>cf`  | n, v | Format code                            |
| `<leader>cd`  | n    | Line diagnostics                       |
| `<leader>cs`  | n    | Symbols (Trouble)                      |
| `<leader>cl`  | n    | LSP definitions / references (Trouble) |
| `<leader>cwa` | n    | Add LSP workspace folder               |
| `<leader>cwr` | n    | Remove LSP workspace folder            |
| `<leader>cwl` | n    | List LSP workspace folders             |

### `<leader>d` Debug

| Keys         | Mode | Description                           |
| ------------ | ---- | ------------------------------------- |
| `<leader>db` | n    | Toggle breakpoint                     |
| `<leader>dB` | n    | Set conditional breakpoint            |
| `<leader>dc` | n    | Start / continue                      |
| `<leader>di` | n    | Step into                             |
| `<leader>do` | n    | Step over                             |
| `<leader>dO` | n    | Step out                              |
| `<leader>du` | n    | Toggle debug UI                       |
| `<leader>dr` | n    | Toggle REPL                           |
| `<leader>dt` | n    | Terminate                             |
| `<F5>`       | n    | Start / continue                      |
| `<F1>`       | n    | Step into                             |
| `<F2>`       | n    | Step over                             |
| `<F3>`       | n    | Step out                              |
| `<F7>`       | n    | Toggle debug UI (last session result) |

### `<leader>f` Find

| Keys         | Mode | Description            |
| ------------ | ---- | ---------------------- |
| `<leader>ff` | n    | Find files             |
| `<leader>ft` | n    | Find git files         |
| `<leader>fg` | n    | Live grep              |
| `<leader>fw` | n    | Grep word under cursor |
| `<leader>fb` | n    | Buffers                |
| `<leader>fo` | n    | Recent files           |
| `<leader>f/` | n    | Search in buffer       |
| `<leader>fd` | n    | Diagnostics            |
| `<leader>fh` | n    | Help tags              |
| `<leader>fk` | n    | Keymaps                |
| `<leader>fr` | n    | Resume last search     |

### `<leader>g` Git

| Keys         | Mode | Description              |
| ------------ | ---- | ------------------------ |
| `<leader>gs` | n    | Git status (telescope)   |
| `<leader>gb` | n    | Git branches             |
| `<leader>gc` | n    | Git commits              |
| `<leader>gd` | n    | Diff view (working tree) |
| `<leader>gh` | n    | File history             |
| `<leader>gq` | n    | Close diff view          |

### `<leader>h` Git hunks

| Keys         | Mode | Description               |
| ------------ | ---- | ------------------------- |
| `<leader>hs` | n    | Stage / unstage hunk      |
| `<leader>hs` | v    | Stage selected lines      |
| `<leader>hr` | n    | Reset hunk                |
| `<leader>hr` | v    | Reset selected lines      |
| `<leader>hS` | n    | Stage buffer              |
| `<leader>hR` | n    | Reset buffer              |
| `<leader>hp` | n    | Preview hunk              |
| `<leader>hi` | n    | Preview hunk inline       |
| `<leader>hb` | n    | Blame line                |
| `<leader>hB` | n    | Toggle line blame         |
| `<leader>hd` | n    | Diff this                 |
| `<leader>hD` | n    | Diff this (cached)        |
| `]c` / `[c`  | n    | Next / previous hunk      |
| `ih`         | o, x | Select hunk (text object) |

### `<leader>l` Launch (terminal apps)

| Keys         | Mode | Description              |
| ------------ | ---- | ------------------------ |
| `<leader>lt` | n    | Terminal                 |
| `<leader>lg` | n    | Lazygit                  |
| `<leader>ld` | n    | Lazydocker               |
| `<leader>lr` | n    | Rainfrog (databases)     |
| `<leader>ls` | n    | Serpl (search / replace) |
| `<leader>lh` | n    | Btop (processes)         |
| `<leader>lc` | n    | Cmus (music)             |

### `<leader>p` Plugins (pack.nvim)

| Keys         | Mode | Description                     |
| ------------ | ---- | ------------------------------- |
| `<leader>pp` | n    | Dashboard                       |
| `<leader>ps` | n    | Sync (install / update / clean) |
| `<leader>pu` | n    | Update                          |
| `<leader>pc` | n    | Clean unused                    |
| `<leader>pP` | n    | Profile                         |

### `<leader>q` Session / quit

| Keys         | Mode | Description                   |
| ------------ | ---- | ----------------------------- |
| `<leader>qq` | n    | Quit all                      |
| `<leader>qs` | n    | Restore session (current dir) |
| `<leader>ql` | n    | Restore last session          |
| `<leader>qd` | n    | Don't save this session       |

### `<leader>r` Run tests / coverage

| Keys         | Mode | Description                 |
| ------------ | ---- | --------------------------- |
| `<leader>rt` | n    | Run nearest test            |
| `<leader>ra` | n    | Run tests in current file   |
| `<leader>rl` | n    | Run last test               |
| `<leader>rd` | n    | Run and debug nearest test  |
| `<leader>rs` | n    | Stop nearest test run       |
| `<leader>ro` | n    | Open test output            |
| `<leader>rS` | n    | Toggle test summary         |
| `<leader>rw` | n    | Watch tests in current file |
| `<leader>rc` | n    | Toggle coverage             |
| `<leader>rC` | n    | Coverage summary            |

### `<leader>t` Tree

| Keys         | Mode | Description                   |
| ------------ | ---- | ----------------------------- |
| `<leader>tt` | n    | Toggle tree view              |
| `<leader>tf` | n    | Focus tree view               |
| `<leader>tc` | n    | Collapse tree view folders    |
| `<leader>ts` | n    | Reveal current buffer in tree |

### `<leader>u` Toggles

| Keys         | Mode | Description              |
| ------------ | ---- | ------------------------ |
| `<leader>uh` | n    | Inlay hints              |
| `<leader>ul` | n    | Diagnostic virtual lines |
| `<leader>uw` | n    | Wrap                     |
| `<leader>us` | n    | Spell                    |
| `<leader>ub` | n    | Line blame               |
| `<leader>uu` | n    | Undotree                 |
| `<leader>uk` | n    | Showkeys                 |
| `<leader>uf` | n    | Format on save           |
| `<leader>ud` | n    | Diagnostics              |
| `<leader>un` | n    | Relative numbers         |
| `<leader>uc` | n    | Conceal                  |
| `<leader>ui` | n    | Invisible chars          |
| `<leader>ut` | n    | Treesitter highlight     |

### `<leader>w` Windows

| Keys        | Mode | Description                                     |
| ----------- | ---- | ----------------------------------------------- |
| `<leader>w` | n    | Proxy to `<C-w>`: all window commands, labelled |

### `<leader>x` Trouble lists

| Keys         | Mode | Description                  |
| ------------ | ---- | ---------------------------- |
| `<leader>xx` | n    | Diagnostics (Trouble)        |
| `<leader>xX` | n    | Buffer diagnostics (Trouble) |
| `<leader>xL` | n    | Location list (Trouble)      |
| `<leader>xQ` | n    | Quickfix list (Trouble)      |
| `]t` / `[t`  | n    | Next / previous Trouble item |

### `gr` LSP

Labels for Neovim's built-in LSP mappings (see `:help lsp-defaults`), plus a few custom ones.

| Keys        | Mode | Description                |
| ----------- | ---- | -------------------------- |
| `gd`        | n    | Go to definition           |
| `gD`        | n    | Go to declaration          |
| `grn`       | n    | Rename                     |
| `gra`       | n, x | Code action                |
| `grr`       | n    | Go to references           |
| `gri`       | n    | Go to implementation       |
| `grt`       | n    | Go to type definition      |
| `grx`       | n    | Run codelens               |
| `gO`        | n    | Document symbols           |
| `K`         | n    | Hover                      |
| `]d` / `[d` | n    | Next / previous diagnostic |

### Other

| Keys    | Mode    | Description                 |
| ------- | ------- | --------------------------- |
| `<Esc>` | n       | Clear search highlight      |
| `jj`    | i       | Exit insert mode            |
| `-`     | n       | Open parent directory (Oil) |
| `s`     | n, x, o | Flash jump                  |
| `S`     | n, x, o | Flash treesitter selection  |
| `r`     | o       | Remote flash                |
| `R`     | o, x    | Treesitter search           |
| `<C-s>` | c       | Toggle flash in search      |

Completion (blink.cmp `enter` preset): `<CR>` accept, `<C-n>` / `<C-p>` select, `<C-Space>` open,
`<C-e>` close, `<Tab>` / `<S-Tab>` jump in snippets, `<C-b>` / `<C-f>` and `<C-d>` scroll docs,
`<C-k>` signature help.
