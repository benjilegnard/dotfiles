-- various plugins
return {

	-- vscode-like breadcrumbs
	{
		"Bekaboo/dropbar.nvim",
		-- optional, but required for fuzzy finder support
		dependencies = { "nvim-telescope/telescope-fzf-native.nvim" },
	},
	-- pretty markdown render
	"MeanderingProgrammer/render-markdown.nvim",
}
