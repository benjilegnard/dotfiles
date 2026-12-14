local custom_header = {
	[[    ____               _ _ __         ______                     __]],
	[[   / __ )___  ____    (_|_) /   ___  / ____/___  ____ __________/ /]],
	[[  / __  / _ \/ __ \  / / / /   / _ \/ / __/ __ \/ __ `/ ___/ __  / ]],
	[[ / /_/ /  __/ / / / / / / /___/  __/ /_/ / / / / /_/ / /  / /_/ /  ]],
	[[/_____/\___/_/ /_/_/ /_/_____/\___/\____/_/ /_/\__,_/_/   \__,_/   ]],
	[[                /___/                                              ]],
	[[ ]],
}

return {
	"nvimdev/dashboard-nvim",
	event = "VimEnter",
	dependencies = { { "nvim-tree/nvim-web-devicons" } },
	config = function()
		require("dashboard").setup({
			theme = "doom",
			config = {
				header = custom_header,
				week_header = {
					enable = false,
				},
				center = {
					{
						action = "Telescope find_files",
						desc = " Find File",
						icon = " ",
						key = "f",
					},
					{
						action = "ene | startinsert",
						desc = " New File",
						icon = " ",
						key = "n",
					},
					{
						action = "Telescope oldfiles",
						desc = " Recent Files",
						icon = " ",
						key = "r",
					},
					{
						action = "Telescope live_grep",
						desc = " Find Text",
						icon = " ",
						key = "g",
					},
					{
						action = "e ~/.config/nvim/ | cd %:p:h",
						desc = " Config",
						icon = " ",
						key = "c",
					},
					{
						action = 'lua require("persistence").load()',
						desc = " Restore Session",
						icon = " ",
						key = "s",
					},
					{
						action = "DiffviewOpen",
						desc = " Diff View",
						icon = "⇆ ",
						key = "d",
					},
					{
						action = "Mason",
						desc = " Mason",
						icon = " ",
						key = "m",
					},
					{
						action = "Pack",
						desc = " Pack",
						icon = "󰏗 ",
						key = "p",
					},
					{
						action = function()
							vim.api.nvim_input("<cmd>qa<cr>")
						end,
						desc = " Quit",
						icon = " ",
						key = "q",
					},
				},
				footer = function()
					local ms = math.floor((vim.uv.hrtime() - vim.g.start_time) / 1e5 + 0.5) / 10
					local version = vim.version()
					local nvim_version_info = "v" .. version.major .. "." .. version.minor .. "." .. version.patch
					local st = require("pack").status()
					return {
						"⚡ Neovim "
							.. nvim_version_info
							.. " loaded "
							.. st.loaded
							.. "/"
							.. st.total
							.. " plugins in "
							.. ms
							.. "ms",
					}
				end,
				vertical_center = true,
			},
		})
	end,
}
