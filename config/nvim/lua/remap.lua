-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
vim.keymap.set("i", "jj", "<Esc>")

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
--
--  See `:help wincmd` for a list of all window commands
vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

-- Launch terminal apps (<leader>l group)
local launchers = {
	{ "t", "", "Terminal" },
	{ "g", "lazygit", "Lazygit" },
	{ "d", "lazydocker", "Lazydocker" },
	{ "r", "rainfrog", "Rainfrog (databases)" },
	{ "s", "serpl", "Serpl (search / replace)" },
	{ "h", "btop", "Btop (processes)" },
	{ "c", "cmus ~/Musique", "Cmus (music)" },
}

for _, launcher in ipairs(launchers) do
	local key, cmd, desc = launcher[1], launcher[2], launcher[3]
	vim.keymap.set("n", "<leader>l" .. key, function()
		vim.cmd("terminal " .. cmd)
		vim.cmd("startinsert")
	end, { desc = desc })
end

-- Quit (<leader>q group, shared with persistence.nvim sessions)
vim.keymap.set("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit all" })

-- Toggles (<leader>u group). Undotree, line blame and showkeys are set in their plugin files.
local function notify_toggle(name, enabled)
	vim.notify(name .. (enabled and " on" or " off"), vim.log.levels.INFO)
end

vim.keymap.set("n", "<leader>uh", function()
	local enabled = not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
	vim.lsp.inlay_hint.enable(enabled, { bufnr = 0 })
	notify_toggle("Inlay hints", enabled)
end, { desc = "Inlay hints" })

vim.keymap.set("n", "<leader>ul", function()
	-- virtual lines (current line only) replace virtual text while enabled
	local enabled = not vim.diagnostic.config().virtual_lines
	vim.diagnostic.config({
		virtual_lines = enabled and { current_line = true } or false,
		virtual_text = not enabled,
	})
	notify_toggle("Diagnostic virtual lines", enabled)
end, { desc = "Diagnostic virtual lines" })

vim.keymap.set("n", "<leader>uw", function()
	vim.wo.wrap = not vim.wo.wrap
	notify_toggle("Wrap", vim.wo.wrap)
end, { desc = "Wrap" })

vim.keymap.set("n", "<leader>us", function()
	vim.wo.spell = not vim.wo.spell
	notify_toggle("Spell", vim.wo.spell)
end, { desc = "Spell" })
