-- Make line numbers default
vim.opt.number = true
-- Add relative line numbers, to help with jumping.
vim.opt.relativenumber = true

vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.smartindent = true

vim.opt.swapfile = false
vim.opt.backup = false
-- Save undo history
vim.opt.undofile = true

vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"

-- Open files with all folds open (folds come from treesitter, see plugins/treesitter.lua)
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99

vim.opt.grepprg = "rg --vimgrep --no-heading --smart-case"
vim.opt.grepformat = "%f:%l:%c:%m"

vim.opt.winborder = "rounded"
-- Diagnostics: full message as virtual lines under the cursor line, short virtual text on the
-- other lines (<leader>ul switches back to virtual text only).
vim.diagnostic.config({
	virtual_text = { current_line = false },
	virtual_lines = {
		current_line = true,
		source = "if_many",
		format = function(d)
			return d.code and string.format("%s [%s]", d.message, d.code) or d.message
		end,
	},
})
-- current_line diagnostics, CursorHold and swap writes wait for this (default 4000 ms)
vim.opt.updatetime = 250

-- Sets how neovim will display certain whitespace characters in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Preview substitutions live, as you type!
vim.opt.inccommand = "split"
