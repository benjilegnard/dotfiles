-- pack.nvim: UI, lazy loading and lazy.nvim-like specs on top of Neovim's native vim.pack.
-- Plugins are installed in stdpath("data")/site/pack/core/opt/, the lockfile is
-- stdpath("config")/nvim-pack-lock.json (both owned by vim.pack).
-- @see https://github.com/igmrrf/pack.nvim
vim.pack.add({ { src = "https://github.com/igmrrf/pack.nvim", version = "main" } }, { confirm = false })
vim.cmd.packadd("pack.nvim")

require("pack").setup({
	performance = { vim_loader = true },
	ui = {
		border = "rounded",
		-- don't pop the dashboard open after installs (use :Pack or <leader>pp)
		auto_open = false,
	},
	plugins = {
		{ "igmrrf/pack.nvim", branch = "main" }, -- pack manages itself
		{ import = "plugins" }, -- ~/.config/nvim/lua/plugins/ folder
	},
})
