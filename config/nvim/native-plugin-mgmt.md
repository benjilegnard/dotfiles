# Migration plan: lazy.nvim → pack.nvim (native `vim.pack`)

## Status (2026-12-14)

Phases 0 to 4 are done on `feature/native-pack`. Phase 5 (switch-over) has not started: try it
first with `NVIM_APPNAME=nvim-pack nvim` (`~/.config/nvim-pack` is a symlink to `config/nvim/`
in the repo).

Reading pack.nvim's source (commit `b7d4052`) during implementation corrected some of the
assumptions below:

- **Implicit laziness exists**: like lazy.nvim, a spec with `cmd`/`event`/`ft`/`keys` is lazy
  when `lazy` is unset. No `lazy = true` was added to those specs.
- **`version = "1.*"` works** (`vim.version.range` accepts it), so blink.cmp is unchanged. It got
  the same commit as in `lazy-lock.json`, and the prebuilt fuzzy binary downloaded fine.
- **`opts` functions are not evaluated**: pack.nvim passes `opts` to `config()` as-is.
  `telescope.lua` now builds its options inside `config`.
- **Default `main` module detection exists** (from the repo name, minus `.nvim`), so the
  `opts = {}` specs work unchanged.
- **Dependencies** only listed by name are registered as "implicit" and load with their parent.
  A later full spec replaces them. Shared libraries are declared once, with `lazy = true`, in
  `lua/plugins/libs.lua` (dropbar and render-markdown, which used to share that file as
  `lua/plugins/init.lua`, now have their own files).
- **`require("pack").stats()` returns a string**, so the dashboard footer uses
  `require("pack").status()` (`loaded`, `total`). It measures the startup time itself, from
  `vim.g.start_time` set at the top of `init.lua`.
- **nvim-coverage has no tags**, so `version = "*"` left the plugin in an inconsistent state
  (`:checkhealth vim.pack` warning). It was removed, and the plugin now tracks the default branch.
- **Lockfile**: `stdpath("config")/nvim-pack-lock.json` (so `config/nvim/nvim-pack-lock.json`
  through the symlink). Disabled plugins (`x` in the dashboard) go to `nvim-pack-extra.json` in
  the same dir.
- **Don't quit Neovim while plugins install**: pack.nvim installs in the background, and quitting
  between clone and checkout leaves an empty plugin directory. Fix it by deleting the folder in
  `site/pack/core/opt/` and restarting.

Test results (headless, `NVIM_APPNAME=nvim-pack`):

- All 48 plugins installed. 33 load at startup; 15 are lazy (cmd/keys/event/ft) or deps of lazy
  plugins.
- Triggers checked:
  - `UIEnter`: which-key, noice, flash, surround
  - `BufReadPre`: lint, persistence
  - `ft = markdown`: markdown-preview
  - commands: `:Trouble`, `:DiffviewOpen`
  - `<leader>db` key: dap, dap-ui and mason-nvim-dap load along with it
- Build hooks: telescope-fzf-native `make` (`libfzf.so`), treesitter `:TSUpdate` + 37 parsers,
  blink binary.
- `:checkhealth pack vim.pack telescope blink.cmp`: no errors. The remaining warnings come from the
  config itself (noice hover disabled, which-key `gc` overlap), not from the migration.
- Startup (`--startuptime`, 5 runs): ~133 ms with pack.nvim vs ~123 ms with lazy.nvim.

Still to check interactively: UI, colors / catppuccin integrations, the dashboard footer, the
`:Pack` dashboard, and the Phase 4 checklist items that need a real UI.

## Why

Neovim 0.12 ships a native package manager, `vim.pack`, which handles cloning, checking out
versions, updates and a lockfile. [pack.nvim](https://github.com/igmrrf/pack.nvim) is a thin layer
on top of it. It adds:

- a lazy.nvim-like spec format (`cmd`, `event`, `ft`, `keys`, `opts`, `config`, `build`,
  `dependencies`, `{ import = "plugins" }`)
- lazy loading
- a floating dashboard (`:Pack`)

The installs, the lockfile and the plugin directories belong to `vim.pack` itself. If pack.nvim
is ever abandoned, the plugins stay installed and can be managed with plain `vim.pack.add()`.

Sources: [README](https://github.com/igmrrf/pack.nvim),
[doc/pack.txt](https://github.com/igmrrf/pack.nvim/blob/main/doc/pack.txt),
[migration example](https://github.com/igmrrf/pack.nvim/blob/main/examples/09_migration_from_lazy.lua),
[announcement](https://dev.to/igmrrf/introducing-packnvim-the-modern-ui-for-neovims-native-package-manager-eii).

## Risks and things to know first

- **Maturity**: small project (one maintainer, a handful of stars). It is declared
  **feature-frozen**: it gets bug fixes and Neovim-compat updates only.
- **Requirements**: Neovim ≥ 0.12 and `git`. The current setup runs v0.13.0, so this is fine.
- **No lazy.nvim compatibility layer**: there is no `:Lazy` command and no `require("lazy")`, and
  `lazy-lock.json` is not imported. Plugins are re-cloned into
  `stdpath("data")/site/pack/core/opt/`, at the latest commit of each tracked branch/tag. Pin the
  plugins that matter (see Phase 2) if you want the same revisions as today.
- **Options not documented by pack.nvim**, which must not be assumed to work:
  - `event = "VeryLazy"`
  - `pin`, `submodules`, `dev`, `url`, `opts_extend`
  - lazy.nvim's automatic `main` module detection (pack.nvim has an explicit `main` key)
- **Lockfile path**: the docs disagree (`nvim-pack-lock.json` in the config dir vs `pack.lock` in
  the data dir). Check on disk after the first start.
- **Known limitations** (from `doc/pack.txt`):
  - A plugin loaded with a raw `vim.pack.add()` _before_ `setup()` does not get its
    `config`/`opts` run. Declare every plugin through pack.nvim only.
  - The first registration of a plugin wins. If a plugin is declared in two places, the second
    spec's `lazy`/`opts`/`keys` are silently ignored. Each plugin must be fully declared in one
    place only (this matters for shared deps like `nvim-web-devicons`, `plenary`, `nui`, `nvim-nio`).
  - `priority` ordering only applies between declarative specs.
- **Implicit laziness**: in lazy.nvim, setting `keys`/`cmd`/`event`/`ft` makes a plugin lazy.
  pack.nvim's docs pair the triggers with `lazy = true`. Plan: set `lazy = true` explicitly
  wherever triggers are used, and check in `:Pack` which plugins are loaded at startup.

## Phase 0: Preparation

1. Back up the current state:
   - `cp ~/.config/nvim/lazy-lock.json ~/lazy-lock.backup.json`, to look up commits for pinning
   - keep `~/.local/share/nvim/lazy/` until the migration is validated
2. Work on the `feature/native-pack` branch (already created and checked out).
3. Try the new config in isolation first, with `NVIM_APPNAME`, so the daily config keeps working:

   ```sh
   ln -s ~/projects/benjilegnard/dotfiles/config/nvim ~/.config/nvim-pack
   NVIM_APPNAME=nvim-pack nvim
   ```

   This uses its own `~/.local/share/nvim-pack/` data dir, so nothing collides with the lazy
   install.

4. Write down a baseline to compare against later:
   - `:Lazy profile` startup time
   - `:checkhealth`
   - the list of loaded plugins on an empty buffer

## Phase 1: Bootstrap (`init.lua` and `lua/lazy-init.lua`)

Replace `lua/lazy-init.lua` with `lua/pack-init.lua`. `vim.pack.add` handles the clone itself,
so the manual `git clone` fallback goes away.

```lua
-- init.lua
vim.loader.enable() -- first line, for module caching
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.opt.termguicolors = true
vim.g.have_nerd_font = true

require("pack-init")
require("remap")
require("set")
```

```lua
-- lua/pack-init.lua
vim.pack.add({ { src = "https://github.com/igmrrf/pack.nvim", branch = "main" } })
vim.cmd.packadd("pack.nvim")

require("pack").setup({
	performance = { vim_loader = true },
	ui = { border = "rounded", auto_open = false },
	plugins = {
		{ "igmrrf/pack.nvim", branch = "main" }, -- pack manages itself
		{ import = "plugins" }, -- lua/plugins/*.lua, unchanged layout
	},
})
```

Settings with no equivalent, to drop:

- `change_detection`: not provided
- `rocks = { enabled = false }`: there is no luarocks support at all

## Phase 2: Plugin specs (`lua/plugins/*.lua`)

Most specs are already in lazy.nvim format and stay as they are. Below is the per-file list of
what needs to change or be checked.

| File                                                                                                                           | Change                                                                                                                                                                                                                                                                                          |
| ------------------------------------------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `catppuccin.lua`                                                                                                               | **Remove the `vim.pack.get` override.** It hid vim.pack from catppuccin's `auto_integrations` because lazy was the manager. Now vim.pack _is_ the manager, and hiding it would break integration detection. Keep `priority = 1000`, `name = "catppuccin"`.                                      |
| `blink.lua`                                                                                                                    | `version = "1.*"` → semver range `version = "^1"`. The release tag must be checked out for blink to download its prebuilt fuzzy binary: check `:checkhealth blink.cmp` after install. Add `lazy = true` (it has `event`).                                                                       |
| `treesitter.lua`                                                                                                               | `branch = "main"`, `lazy = false`, `build = ":TSUpdate"` are all supported. Check that the build hook runs on first install (`:Pack build nvim-treesitter` otherwise).                                                                                                                          |
| `telescope.lua`                                                                                                                | `telescope-fzf-native` dependency has `build = "make"`: check it compiled (the `pcall(load_extension, "fzf")` hides failures; run `:checkhealth telescope`).                                                                                                                                    |
| `dashboard.lua`                                                                                                                | Footer uses `require("lazy").stats()` (`startuptime`, `loaded`, `count`) → `require("pack").stats()`. Its return fields are not documented: inspect with `:lua =require("pack").stats()` and adapt. Replace the `Lazy` menu entry (`action = "Lazy"`, key `l`) with `action = "Pack"`, key `p`. |
| `flash.lua`, `noice.lua`, `surround.lua`, `which-key.lua`                                                                      | Use `event = "VeryLazy"`, a lazy.nvim-only user event. Replace with `event = "UIEnter"` (or `lazy = false` for noice and which-key, which must be ready early).                                                                                                                                 |
| `barbar.lua`, `oil.lua`, `hardtime.lua`                                                                                        | `lazy = false` + `keys`: supported. With pack.nvim, check that `keys` are still mapped when the plugin is not lazy (else move them to `config`).                                                                                                                                                |
| `coverage.lua`                                                                                                                 | `version = "*"` → drop it (track default branch) or use `version = "^0"` / a `tag`.                                                                                                                                                                                                             |
| `debug.lua`, `diffview.lua`, `trouble.lua`, `persistence.lua`, `showkeys.lua`, `markdown-preview.lua`, `lint.lua`              | Have `keys`/`cmd`/`event`/`ft` triggers: add `lazy = true`.                                                                                                                                                                                                                                     |
| `neotest.lua`, `gitsigns.lua`, `nvim-tree.lua`, `undotree.lua`, `conform.lua`, `lualine.lua`, `lspconfig.lua`, `neoscroll.lua` | No triggers, so they load eagerly as with lazy.nvim. Nothing to change. Possible later improvement: lazy-load undotree / nvim-tree with `keys`.                                                                                                                                                 |
| `lualine.lua`                                                                                                                  | Optional: `extensions = { "pack" }` to theme the `:Pack` window.                                                                                                                                                                                                                                |
| `which-key.lua`                                                                                                                | Optional: add a `<leader>p` group ("Plugins") with `<leader>pp` → `:Pack`, `<leader>ps` → `:Pack sync`, `<leader>pu` → `:Pack update`, `<leader>pc` → `:Pack clean`.                                                                                                                            |

Shared dependencies: because of "first registration wins", declare each shared lib once, in the
dedicated `lua/plugins/libs.lua` (formerly `init.lua`; dropbar and render-markdown moved to their own files), with
`lazy = true` so they load only when a plugin depending on them does:

- `nvim-lua/plenary.nvim`
- `nvim-neotest/nvim-nio`
- `MunifTanjim/nui.nvim`
- `nvim-tree/nvim-web-devicons`
- `nvim-telescope/telescope-fzf-native.nvim` (with `build = "make"`; also used by dropbar)

The other specs then list them as plain strings in `dependencies`.

Optional pinning: `vim.pack` has no equivalent of lazy-lock's commit-per-branch import. For
plugins whose revision matters (blink, treesitter, catppuccin), copy the commit from
`lazy-lock.backup.json` into `commit = "..."` for the first install, then remove it once
everything works.

## Phase 3: Lockfile and dotfiles plumbing

- Find the lockfile pack.nvim actually writes (`ls ~/.config/nvim-pack/` and
  `~/.local/share/nvim-pack/site/pack/core/`).
- If it lives in the config dir (`nvim-pack-lock.json`), commit it in `config/nvim/` like
  `lazy-lock.json` should have been. Note: `sync-back.sh` only copies files that already exist in
  the repo, so add it to the repo once by hand.
- Ansible is not used on this machine: the config is deployed by copying `config/nvim/` to
  `~/.config/nvim` (see Phase 5).

## Phase 4: Validation (in `NVIM_APPNAME=nvim-pack`)

1. Start: everything installs (`:Pack` dashboard, no errors in `:Pack` logs `l` /
   `stdpath("log")/nvim-pack.log`).
2. `:checkhealth pack`, `:checkhealth vim.pack`, `:checkhealth` (compare to baseline).
3. Build hooks: treesitter parsers installed, fzf-native compiled, blink binary present.
4. Startup time: `:Pack profile` vs the `:Lazy profile` baseline.
5. Go through the mappings tables in `README.md`: every `<leader>` group in which-key, flash `s`/`S`,
   Oil `-`, debug `<F5>`, neotest `<leader>rt`, coverage, diffview, trouble.
6. Lazy-loading check: on an empty buffer, `:Pack` should show the `cmd`/`keys` plugins
   (diffview, trouble, dap, coverage, persistence...) as not loaded, and they must load when
   triggered.
7. Colorscheme integrations: telescope, which-key, noice, barbar and gitsigns highlights look
   like before (catppuccin `auto_integrations`).
8. Dashboard footer shows plugin count / startup time.

## Phase 5: Switch-over and cleanup

1. Merge `feature/native-pack` into `main`, then copy the config to `~/.config/nvim`:

   ```sh
   rsync -a --delete --exclude nvim-pack-lock.json \
     ~/projects/benjilegnard/dotfiles/config/nvim/ ~/.config/nvim/
   ```

   `--delete` removes files that no longer exist in the repo (`lua/lazy-init.lua`, and the old
   `minty.lua` / `neogit.lua` still present in `~/.config/nvim`). The exclude keeps the live
   lockfile. A plain `cp -r` would leave those stale files behind, and lazy-style leftovers in
   `lua/plugins/` would still be imported. Then start `nvim` and run `:Pack sync`.

2. Delete the lazy leftovers once satisfied:
   - `~/.local/share/nvim/lazy/`
   - `~/.local/state/nvim/lazy/`
   - `~/.config/nvim/lazy-lock.json`
   - the `~/.config/nvim-pack` symlink and `~/.local/share/nvim-pack/` test dirs
3. Update `README.md`: plugin manager line (`lazy.nvim` → `pack.nvim`), the plugins table (replace
   the lazy.nvim row), and the new `<leader>p` mappings if added.

## Rollback

Everything stays reversible until Phase 5, step 2:

- `git switch main` and copy `config/nvim/` back to `~/.config/nvim` the same way
- the lazy install in `~/.local/share/nvim/lazy/` is untouched
- the pack install lives in a separate `NVIM_APPNAME` data dir

After cleanup, rolling back means reverting the merge and letting the lazy bootstrap re-clone,
using `lazy-lock.backup.json` + `:Lazy restore` to get the old revisions back.

## Fallback: plain `vim.pack` without pack.nvim

If pack.nvim turns out unreliable, the same plugins can be managed with core only:

- `vim.pack.add({ "https://github.com/..." , ... })` in one file
- `setup()` calls in `plugin/` files
- `build` steps via the `PackChanged` autocmd

This gives up lazy loading and the UI but has no third-party dependency. The `opts`/`config`
bodies of the current specs can be reused as-is.
