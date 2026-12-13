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
