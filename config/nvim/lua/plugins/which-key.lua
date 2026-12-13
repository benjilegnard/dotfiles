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
			-- <leader> groups
			{
				"<leader>b",
				group = "Buffers",
				-- lists open buffers as 0-9 entries in the popup
				expand = function()
					return require("which-key.extras").expand.buf()
				end,
			},
			{ "<leader>c", group = "Code (Trouble)" },
			{ "<leader>d", group = "Debug" },
			{ "<leader>f", group = "Find / format" },
			{ "<leader>g", group = "Git" },
			{ "<leader>h", group = "Git hunks" },
			{ "<leader>l", group = "Launch (terminal apps)" },
			{ "<leader>r", group = "Run tests / coverage", icon = { icon = "󰙨", color = "green" } },
			{ "<leader>S", group = "Session" },
			{ "<leader>t", group = "Tree" },
			{ "<leader>w", group = "LSP workspace" },
			{ "<leader>x", group = "Trouble lists" },

			-- built-in LSP mappings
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
