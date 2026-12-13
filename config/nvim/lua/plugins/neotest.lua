return {
	"nvim-neotest/neotest",
	dependencies = {
		-- neotest deps
		"nvim-neotest/nvim-nio",
		"nvim-lua/plenary.nvim",
		"nvim-treesitter/nvim-treesitter",
		-- tests adapters
		"nvim-neotest/neotest-jest",
		"marilari88/neotest-vitest",
		"lawrence-laz/neotest-zig",
		"rouge8/neotest-rust",
	},
	config = function()
		require("neotest").setup({
			adapters = {
				require("neotest-jest")({
					jestCommand = "npx jest",
					-- The default lookup calls vim.fn.glob() inside an async task, which fails with
					-- E5560 ("must not be called in a fast event") when running a whole file.
					-- vim.fs.root / vim.uv are safe there.
					jestConfigFile = function(file_path)
						local names = { "jest.config.ts", "jest.config.js", "jest.config.mjs", "jest.config.cjs" }
						local root = vim.fs.root(file_path, names)
						if not root then
							return nil
						end
						for _, name in ipairs(names) do
							local config = root .. "/" .. name
							if vim.uv.fs_stat(config) then
								return config
							end
						end
					end,
				}),
				require("neotest-zig")({
					dap = {
						adapter = "lldb",
					},
				}),
				require("neotest-vitest")({}),
				require("neotest-rust")({
					args = { "--no-capture" },
					dap_adapter = "lldb",
				}),
			},
		})

		local runNearest = function()
			require("neotest").run.run()
		end
		vim.keymap.set("n", "<leader>rt", runNearest, { desc = "Run nearest test" })

		local runCurrent = function()
			require("neotest").run.run(vim.fn.expand("%"))
		end
		vim.keymap.set("n", "<leader>ra", runCurrent, { desc = "Run test in current file" })

		local runDebug = function()
			require("neotest").run.run({ strategy = "dap" })
		end
		vim.keymap.set("n", "<leader>rd", runDebug, { desc = "Run and debug nearest test" })

		local runStopTest = function()
			require("neotest").run.stop()
		end
		vim.keymap.set("n", "<leader>rs", runStopTest, { desc = "Stop nearest test run" })

		local runOutput = function()
			require("neotest").output.open()
		end
		vim.keymap.set("n", "<leader>ro", runOutput, { desc = "Open test output" })
	end,
}
