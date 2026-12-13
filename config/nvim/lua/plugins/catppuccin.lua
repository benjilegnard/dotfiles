-- setup must be called before loading
return {
	"catppuccin/nvim",
	name = "catppuccin",
	priority = 1000,
	config = function()
		-- auto_integrations detects plugins through lazy.nvim *and* vim.pack.get(). On 0.12+,
		-- vim.pack.get() creates ~/.local/share/nvim/site/pack/core/opt on every start, which
		-- lazy's health check reports as "existing packages". vim.pack is not used here, so
		-- hide it while catppuccin runs its detection.
		local pack_get = vim.pack.get
		vim.pack.get = function()
			return {}
		end
		require("catppuccin").setup({
			flavour = "mocha", -- latte, frappe, macchiato, mocha
			background = { -- :h background
				light = "latte",
				dark = "mocha",
			},
			transparent_background = true, -- disables setting the background color.
			show_end_of_buffer = false, -- shows the '~' characters after the end of buffers
			term_colors = false, -- sets terminal colors (e.g. `g:terminal_color_0`)
			dim_inactive = {
				enabled = false, -- dims the background color of inactive window
				shade = "dark",
				percentage = 0.15, -- percentage of the shade to apply to the inactive window
			},
			no_italic = false, -- Force no italic
			no_bold = false, -- Force no bold
			no_underline = false, -- Force no underline
			styles = { -- Handles the styles of general hi groups (see `:h highlight-args`):
				comments = { "italic" }, -- Change the style of comments
				conditionals = { "italic" },
				loops = {},
				functions = {},
				keywords = {},
				strings = {},
				variables = {},
				numbers = {},
				booleans = {},
				properties = {},
				types = {},
				operators = {},
			},
			color_overrides = {},
			custom_highlights = {},
			auto_integrations = true,
		})
		vim.pack.get = pack_get
		vim.cmd.colorscheme("catppuccin")
	end,
}
