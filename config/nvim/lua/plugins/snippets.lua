return {
	"garymjr/nvim-snippets",
	event = "InsertEnter",
	dependencies = { "rafamadriz/friendly-snippets" },
	opts = {
		-- load the VSCode-style snippets from friendly-snippets
		friendly_snippets = true,
		-- your own snippets go in ~/.config/nvim/snippets/ (default search path)
	},
}
