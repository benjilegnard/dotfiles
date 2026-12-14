-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
vim.keymap.set("i", "jj", "<Esc>")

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
		vim.b.launcher = desc
	end, { desc = desc })
end

local term_group = vim.api.nvim_create_augroup("UserTerminal", {})

-- Start terminals in insert (terminal) mode, when they open in the current window
-- (terminals opened in the background by plugins don't steal the mode).
vim.api.nvim_create_autocmd("TermOpen", {
	group = term_group,
	desc = "Start terminals in insert mode",
	callback = function(ev)
		if vim.api.nvim_get_current_buf() == ev.buf then
			vim.cmd.startinsert()
		end
	end,
})

-- Close the terminal buffer when its process exits (no "[Process exited]" leftover), for the
-- launchers above and for plain shells (`:term`), whatever the exit code. Neovim's default only
-- does it for a plain shell exiting with 0. Other terminals (dap, plugins) keep their output.
vim.api.nvim_create_autocmd("TermClose", {
	group = term_group,
	nested = true,
	desc = "Close launcher and shell terminals on exit",
	callback = function(ev)
		-- neovim's own handler may already have deleted it (plain shell exiting with 0)
		if not vim.api.nvim_buf_is_valid(ev.buf) then
			return
		end
		local argv = vim.api.nvim_get_chan_info(vim.bo[ev.buf].channel).argv or {}
		local name = vim.b[ev.buf].launcher
		if not name and table.concat(argv, " ") ~= vim.o.shell then
			return
		end
		local status = vim.v.event.status
		if status ~= 0 then
			vim.notify(("%s exited with code %d"):format(name or "Shell", status), vim.log.levels.WARN)
		end
		vim.schedule(function()
			if vim.api.nvim_buf_is_valid(ev.buf) then
				vim.api.nvim_buf_delete(ev.buf, { force = true })
			end
		end)
	end,
})

-- Plugins (<leader>p group, pack.nvim)
vim.keymap.set("n", "<leader>pp", "<cmd>Pack<cr>", { desc = "Dashboard" })
vim.keymap.set("n", "<leader>ps", "<cmd>Pack sync<cr>", { desc = "Sync (install / update / clean)" })
vim.keymap.set("n", "<leader>pu", "<cmd>Pack update<cr>", { desc = "Update" })
vim.keymap.set("n", "<leader>pc", "<cmd>Pack clean<cr>", { desc = "Clean unused" })
vim.keymap.set("n", "<leader>pP", "<cmd>Pack profile<cr>", { desc = "Profile" })

-- Quit (<leader>q group, shared with persistence.nvim sessions)
vim.keymap.set("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit all" })

-- Toggles (<leader>u group). Undotree, line blame, showkeys and format on save are set in their plugin files.
local function notify_toggle(name, enabled)
	vim.notify(name .. (enabled and " on" or " off"), vim.log.levels.INFO)
end

vim.keymap.set("n", "<leader>uh", function()
	local enabled = not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
	vim.lsp.inlay_hint.enable(enabled, { bufnr = 0 })
	notify_toggle("Inlay hints", enabled)
end, { desc = "Inlay hints" })

vim.keymap.set("n", "<leader>ul", function()
	-- on: virtual lines on the cursor line, virtual text on the others (default, see set.lua)
	-- off: virtual text on every line
	local enabled = not vim.diagnostic.config().virtual_lines
	vim.diagnostic.config({
		virtual_lines = enabled and { current_line = true } or false,
		virtual_text = enabled and { current_line = false } or true,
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

vim.keymap.set("n", "<leader>ud", function()
	local enabled = not vim.diagnostic.is_enabled()
	vim.diagnostic.enable(enabled)
	notify_toggle("Diagnostics", enabled)
end, { desc = "Diagnostics" })

vim.keymap.set("n", "<leader>un", function()
	vim.wo.relativenumber = not vim.wo.relativenumber
	notify_toggle("Relative numbers", vim.wo.relativenumber)
end, { desc = "Relative numbers" })

vim.keymap.set("n", "<leader>uc", function()
	vim.wo.conceallevel = vim.wo.conceallevel == 0 and 2 or 0
	notify_toggle("Conceal", vim.wo.conceallevel > 0)
end, { desc = "Conceal" })

vim.keymap.set("n", "<leader>ui", function()
	vim.wo.list = not vim.wo.list
	notify_toggle("Invisible chars", vim.wo.list)
end, { desc = "Invisible chars" })

vim.keymap.set("n", "<leader>ut", function()
	local enabled = not vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()]
	if enabled then
		vim.treesitter.start()
	else
		vim.treesitter.stop()
	end
	notify_toggle("Treesitter highlight", enabled)
end, { desc = "Treesitter highlight" })
