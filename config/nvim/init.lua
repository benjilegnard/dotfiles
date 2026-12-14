-- startup timestamp, shown in the dashboard footer
vim.g.start_time = vim.uv.hrtime()

-- Make sure to set `mapleader` before pack.nvim so your mappings are correct
vim.g.mapleader = " "
vim.g.maplocalleader = " "
-- disable netrw at the very start of your init.lua
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- optionally enable 24-bit colour
vim.opt.termguicolors = true

-- yes
vim.g.have_nerd_font = true

-- files loaded from ~/.config/nvim/lua folder
require("pack-init")
require("remap")
require("set")
