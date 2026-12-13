return {
	"romgrk/barbar.nvim",
	-- keys would make it lazy, but the tabline must show at startup
	lazy = false,
	dependencies = {
		"lewis6991/gitsigns.nvim", -- OPTIONAL: for git status
		"nvim-tree/nvim-web-devicons", -- OPTIONAL: for file icons
	},
	opts = {
		animation = false,
	},
	keys = {
		{ "<leader>bp", "<cmd>BufferPick<cr>", desc = "Pick buffer" },
		{ "<leader>bc", "<cmd>BufferClose<cr>", desc = "Close buffer" },
		{ "<leader>bo", "<cmd>BufferCloseAllButCurrentOrPinned<cr>", desc = "Close other buffers" },
		{ "<leader>bP", "<cmd>BufferPin<cr>", desc = "Pin / unpin buffer" },
	},
}
