-- Standalone server setup using built-in Neovim features.
-- Space e browses files, Ctrl-S saves and Space Y copies the whole file.
-- Select text and press Space y to copy just the selection.

vim.g.mapleader = " "

local opt = vim.opt
opt.number = true
opt.cursorline = true
opt.scrolloff = 5
opt.ignorecase = true
opt.smartcase = true
opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.splitbelow = true
opt.splitright = true
opt.undofile = true

-- Send explicit + register copies to the terminal, even over SSH.
-- Keep ordinary yanks, deletes and pastes local to Neovim.
if vim.env.TMUX then
    vim.g.clipboard = "tmux"
elseif vim.env.SSH_TTY or vim.env.SSH_CONNECTION then
    vim.g.clipboard = "osc52"
end

local map = vim.keymap.set
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Copy to system clipboard" })
map("n", "<leader>Y", 'gg"+yG<C-o>', { desc = "Copy entire file" })
map({ "n", "i" }, "<C-s>", "<Cmd>write<CR>", { desc = "Save" })
map("n", "<Esc>", "<Cmd>nohlsearch<CR>", { desc = "Clear search highlighting" })
map("n", "<leader>e", "<Cmd>Explore<CR>", { desc = "Browse files" })

vim.api.nvim_create_autocmd("TextYankPost", {
    callback = function()
        vim.hl.hl_op()
    end,
})
