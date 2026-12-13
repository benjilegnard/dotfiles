return {
	"andythigpen/nvim-coverage",
	version = "*",
	cmd = { "Coverage", "CoverageLoad", "CoverageToggle", "CoverageSummary" },
	keys = {
		{
			"<leader>rc",
			function()
				local coverage = require("coverage")
				-- the first press loads the report and shows the signs, then it toggles them
				if vim.g.coverage_loaded then
					coverage.toggle()
				else
					coverage.load(true)
					vim.g.coverage_loaded = true
				end
			end,
			desc = "Toggle coverage",
		},
		{
			"<leader>rC",
			function()
				require("coverage").summary()
			end,
			desc = "Coverage summary",
		},
	},
	config = function()
		require("coverage").setup({
			auto_reload = true,
		})
	end,
}
