return {
	"neovim/nvim-lspconfig",
	dependencies = {
		"mason-org/mason.nvim",
		"mason-org/mason-lspconfig.nvim",
		"hrsh7th/cmp-nvim-lsp",
		"hrsh7th/cmp-buffer",
		"hrsh7th/cmp-path",
		"hrsh7th/cmp-cmdline",
		"hrsh7th/nvim-cmp",
		"b0o/schemastore.nvim",
	},
	config = function()
		local cmp = require("cmp")
		local cmp_lsp = require("cmp_nvim_lsp")
		local capabilities =
			vim.tbl_deep_extend("force", {}, vim.lsp.protocol.make_client_capabilities(), cmp_lsp.default_capabilities())

		-- Default config for all LSP servers
		vim.lsp.config("*", {
			capabilities = capabilities,
		})

		-- Server-specific config
		vim.lsp.config("lua_ls", {
			settings = {
				Lua = {
					runtime = { version = "LuaJIT" },
					diagnostics = {
						globals = { "vim", "it", "describe", "before_each", "after_each" },
					},
					workspace = {
						library = { vim.env.VIMRUNTIME },
					},
					telemetry = { enable = false },
				},
			},
		})

		vim.lsp.config("yamlls", {
			settings = {
				yaml = {
					format = {
						enable = true,
						singleQuote = true,
					},
					validate = true,
					hover = true,
					completion = true,
					schemaStore = {
						-- You must disable built-in schemaStore support if you want to use
						-- this plugin and its advanced options like `ignore`.
						enable = false,
						-- Avoid TypeError: Cannot read properties of undefined (reading 'length')
						url = "",
					},
					schemas = require("schemastore").yaml.schemas(),
				},
			},
		})

		vim.lsp.config("jsonls", {
			settings = {
				json = {
					schemas = require("schemastore").json.schemas(),
					validate = { enable = true },
				},
			},
		})

		-- The eslint LSP is the only ESLint source (nvim-lint only runs oxlint for js/ts).
		-- Run ESLint from the project root (workspace folder) instead of the nearest package.json
		-- ("auto"): in monorepos, a root flat config with paths like `projects/x/tsconfig.json`
		-- otherwise fails with "Parsing error: Cannot read file".
		vim.lsp.config("eslint", {
			settings = {
				workingDirectory = { mode = "location" },
			},
		})

		vim.lsp.config("rust_analyzer", {
			settings = {
				["rust-analyzer"] = {
					check = {
						command = "clippy",
						extraArgs = { "--", "-W", "clippy::pedantic" },
					},
				},
			},
		})

		require("mason").setup()

		-- Non-LSP tools (mason-lspconfig only handles servers): linters used by nvim-lint (lint.lua).
		-- Installed in the background on startup when missing.
		local mason_tools = { "shellcheck", "jsonlint", "yamllint", "ansible-lint", "markdownlint" }
		local registry = require("mason-registry")
		registry.refresh(function()
			for _, name in ipairs(mason_tools) do
				local ok, pkg = pcall(registry.get_package, name)
				if ok and not pkg:is_installed() and not pkg:is_installing() then
					pkg:install()
				end
			end
		end)
		require("mason-lspconfig").setup({
			ensure_installed = {
				"angularls",
				"ansiblels",
				"bashls",
				"cssls",
				"eslint",
				"html",
				"jdtls",
				"jsonls",
				"lua_ls",
				"ltex_plus",
				"rust_analyzer",
				"tailwindcss",
				"ts_ls",
				"vimls",
				"yamlls",
				"zls",
			},
			-- automatic_enable = true is the default; it calls vim.lsp.enable() for all installed servers
		})
		local compare = require("cmp.config.compare")

		-- Deprioritize completions from test libraries
		local deprioritize_test_imports = function(entry1, entry2)
			local test_libs = { vitest = true, jest = true, mocha = true, chai = true }
			local item1 = entry1:get_completion_item()
			local item2 = entry2:get_completion_item()
			local desc1 = (item1.labelDetails and item1.labelDetails.description) or item1.detail or ""
			local desc2 = (item2.labelDetails and item2.labelDetails.description) or item2.detail or ""
			local is_test1 = false
			local is_test2 = false
			for lib in pairs(test_libs) do
				if desc1:find(lib, 1, true) then
					is_test1 = true
				end
				if desc2:find(lib, 1, true) then
					is_test2 = true
				end
			end
			if is_test1 ~= is_test2 then
				return not is_test1
			end
			return nil
		end

		cmp.setup({
			snippet = {
				expand = function(args)
					vim.snippet.expand(args.body)
				end,
			},
			sorting = {
				comparators = {
					deprioritize_test_imports,
					compare.offset,
					compare.exact,
					compare.score,
					compare.recently_used,
					compare.locality,
					compare.kind,
					compare.length,
					compare.order,
				},
			},
			mapping = cmp.mapping.preset.insert({
				["<C-n>"] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Select }),
				["<C-p>"] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Select }),
				["<C-d>"] = cmp.mapping.scroll_docs(-4),
				["<C-f>"] = cmp.mapping.scroll_docs(4),
				["<C-Space>"] = cmp.mapping.complete(),
				["<C-e>"] = cmp.mapping.close(),
				["<CR>"] = cmp.mapping.confirm({
					behavior = cmp.ConfirmBehavior.Replace,
					select = true,
				}),
			}),
			sources = cmp.config.sources({
				{ name = "nvim_lsp" },
				{ name = "snippets" },
				{ name = "path" },
				{ name = "buffer" },
			}),
		})

		-- `/` search cmdline completion from buffer
		cmp.setup.cmdline({ "/", "?" }, {
			mapping = cmp.mapping.preset.cmdline(),
			sources = {
				{ name = "buffer" },
			},
		})

		-- `:` command cmdline completion with path support
		cmp.setup.cmdline(":", {
			mapping = cmp.mapping.preset.cmdline(),
			sources = cmp.config.sources({
				{ name = "path" },
			}, {
				{ name = "cmdline" },
			}),
		})

		-- Global mappings.
		-- See `:help vim.diagnostic.*` for documentation on any of the below functions
		vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
		vim.keymap.set("n", "[d", function()
			vim.diagnostic.jump({ count = -1, float = true })
		end, { desc = "Go to previous diagnostic" })
		vim.keymap.set("n", "]d", function()
			vim.diagnostic.jump({ count = 1, float = true })
		end, { desc = "Go to next diagnostic" })

		-- Use LspAttach autocommand to only map the following keys
		-- after the language server attaches to the current buffer
		vim.api.nvim_create_autocmd("LspAttach", {
			group = vim.api.nvim_create_augroup("UserLspConfig", {}),
			callback = function(ev)
				-- Only the mappings without a built-in default are defined here.
				-- See `:help lsp-defaults`.
				vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { buffer = ev.buf, desc = "Go to declaration" })
				vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf, desc = "Go to definition" })
				vim.keymap.set(
					"n",
					"<leader>cwa",
					vim.lsp.buf.add_workspace_folder,
					{ buffer = ev.buf, desc = "Add workspace folder" }
				)
				vim.keymap.set(
					"n",
					"<leader>cwr",
					vim.lsp.buf.remove_workspace_folder,
					{ buffer = ev.buf, desc = "Remove workspace folder" }
				)
				vim.keymap.set("n", "<leader>cwl", function()
					print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
				end, { buffer = ev.buf, desc = "List workspace folders" })
			end,
		})
	end,
}
