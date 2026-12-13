local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
	local out = vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable", -- latest stable release
		lazypath,
	})
	-- clone failed (no network, git missing...): show the git output and stop here,
	-- instead of failing later on require("lazy")
	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({
			{ "Failed to clone lazy.nvim:\n", "ErrorMsg" },
			{ out, "WarningMsg" },
			{ "\nPress any key to exit..." },
		}, true, {})
		vim.fn.getchar()
		os.exit(1)
	end
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	spec = "plugins", -- ~/.config/nvim/lua/plugins/ folder
	change_detection = { notify = false },
	-- no plugin needs luarocks (`:checkhealth lazy` says so); disabling it removes the
	-- hererocks / luarocks health errors
	rocks = { enabled = false },
	-- lazy defaults to border = "none" and ignores 'winborder' (unlike mason)
	ui = { border = "rounded" },
})
