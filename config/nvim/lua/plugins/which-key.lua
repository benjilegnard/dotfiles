return {
	"folke/which-key.nvim",
	event = "VeryLazy",
	dependencies = {
		"nvim-tree/nvim-web-devicons",
	},
	init = function()
		vim.o.timeout = true
		vim.o.timeoutlen = 300
	end,
	opts = {
		-- Labels only (no rhs): readable names for Neovim's built-in LSP mappings,
		-- whose own descriptions are raw function names like "vim.lsp.buf.rename()".
		spec = {
			{ "gr", group = "LSP" },
			{ "grn", desc = "Rename" },
			{ "gra", desc = "Code action", mode = { "n", "x" } },
			{ "grr", desc = "Go to references" },
			{ "gri", desc = "Go to implementation" },
			{ "grt", desc = "Go to type definition" },
			{ "grx", desc = "Run codelens" },
			{ "gO", desc = "Document symbols" },
			{ "K", desc = "Hover" },
		},
	},
}
