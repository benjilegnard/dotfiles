-- Filetypes formatted on demand only (<leader>cf), never on save.
local formatting_on_demand = { "markdown" }

return {
	"stevearc/conform.nvim",
	config = function()
		require("conform").setup({
			formatters_by_ft = {
				lua = { "stylua" },
				-- You can customize some of the format options for the filetype (:help conform.format)
				rust = {
					"rustfmt",
					lsp_format = "fallback",
				},
				-- Conform will run the first available formatter
				javascript = {
					"prettierd",
					"prettier",
					stop_after_first = true,
				},
				typescript = {
					"prettierd",
					"prettier",
					stop_after_first = true,
				},
				javascriptreact = { "prettierd", "prettier", stop_after_first = true },
				typescriptreact = { "prettierd", "prettier", stop_after_first = true },
				html = {
					"prettierd",
					"prettier",
					stop_after_first = true,
				},
				css = { "prettierd", "prettier", stop_after_first = true },
				scss = { "prettierd", "prettier", stop_after_first = true },
				yaml = { "prettierd", "prettier", stop_after_first = true },
				json = {
					"oxfmt",
					"prettierd",
					"prettier",
					stop_after_first = true,
				},
				markdown = {
					"prettierd",
					"prettier",
					"oxfmt",
					stop_after_first = true,
				},
			},
			format_on_save = function(bufnr)
				if vim.g.disable_autoformat or vim.tbl_contains(formatting_on_demand, vim.bo[bufnr].filetype) then
					return
				end
				return { timeout_ms = 500, lsp_format = "fallback" }
			end,
		})

		vim.keymap.set({ "n", "v" }, "<leader>cf", function()
			require("conform").format({
				async = true,
			}, function(err)
				if not err then
					-- leave visual mode after formatting
					local mode = vim.api.nvim_get_mode().mode
					if vim.startswith(string.lower(mode), "v") then
						vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", true)
					end
				end
			end)
		end, {
			desc = "Format code",
		})

		-- toggle (<leader>u group), checked by format_on_save above
		vim.keymap.set("n", "<leader>uf", function()
			vim.g.disable_autoformat = not vim.g.disable_autoformat
			vim.notify("Format on save " .. (vim.g.disable_autoformat and "off" or "on"), vim.log.levels.INFO)
		end, { desc = "Format on save" })
	end,
}
