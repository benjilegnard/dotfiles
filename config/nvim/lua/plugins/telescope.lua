return {
	"nvim-telescope/telescope.nvim",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-telescope/telescope-ui-select.nvim",
		{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
		"nvim-treesitter/nvim-treesitter",
		"nvim-tree/nvim-web-devicons",
	},
	-- function so `telescope.themes` is only required when the plugin loads
	opts = function()
		return {
			extensions = {
				["ui-select"] = {
					require("telescope.themes").get_dropdown({
						-- even more opts
					}),
				},
			},
			pickers = {},
		}
	end,
	config = function(_, opts)
		local telescope = require("telescope")
		telescope.setup(opts)
		telescope.load_extension("ui-select")
		-- native sorter, skipped if the C library was not built
		pcall(telescope.load_extension, "fzf")

		local builtin = require("telescope.builtin")

		vim.keymap.set("n", "<leader>ff", builtin.find_files, {
			desc = "Find files",
		})
		vim.keymap.set("n", "<leader>ft", builtin.git_files, {
			desc = "Find git files",
		})
		vim.keymap.set("n", "<leader>fg", builtin.live_grep, {
			desc = "Live grep",
		})
		vim.keymap.set("n", "<leader>fb", builtin.buffers, {
			desc = "Buffers",
		})
		vim.keymap.set("n", "<leader>fh", builtin.help_tags, {
			desc = "Help tags",
		})
		vim.keymap.set("n", "<leader>fr", builtin.resume, {
			desc = "Resume last search",
		})
	end,
}
