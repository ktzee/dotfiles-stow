-- Workstation defaults for editing, display, search and the clipboard.
-- Space is the leader. Set have_nerd_font to false if icons look broken.

vim.g.mapleader = " "
vim.g.maplocalleader = " "
-- lua/plugins/mini.lua and lua/plugins/telescope.lua share this icon setting.
vim.g.have_nerd_font = true

local opt = vim.opt
opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.termguicolors = true
opt.winborder = "rounded"
opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.virtualedit = "block"
opt.showmode = false
opt.clipboard = "unnamedplus"
opt.breakindent = true
opt.undofile = true
opt.ignorecase = true
opt.smartcase = true
opt.signcolumn = "yes"
opt.updatetime = 250
opt.timeoutlen = 300
opt.splitright = true
opt.splitbelow = true
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
opt.inccommand = "split"
opt.cursorline = true
opt.scrolloff = 10
