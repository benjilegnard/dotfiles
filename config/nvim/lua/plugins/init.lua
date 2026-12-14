-- various plugins
return {
	-- Shared libraries, declared once here. pack.nvim keeps the first full spec of a plugin
	-- and ignores later ones, so the other specs only list them by name in `dependencies`.
	-- lazy: loaded along with the plugin that depends on them (or on `require()`).
	{ "nvim-lua/plenary.nvim", lazy = true },
	{ "nvim-neotest/nvim-nio", lazy = true },
	{ "MunifTanjim/nui.nvim", lazy = true },
	{ "nvim-tree/nvim-web-devicons", lazy = true },
	-- native fzf sorter, used by telescope and dropbar
	{ "nvim-telescope/telescope-fzf-native.nvim", lazy = true, build = "make" },

	-- vscode-like breadcrumbs
	{
		"Bekaboo/dropbar.nvim",
		-- optional, but required for fuzzy finder support
		dependencies = { "nvim-telescope/telescope-fzf-native.nvim" },
	},
	-- pretty markdown render
	"MeanderingProgrammer/render-markdown.nvim",
}
