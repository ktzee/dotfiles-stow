-- Odin buffers only. Press F5 to save and run the project with odin run .
-- Start Neovim in the project directory or use :cd to change it.

vim.keymap.set({ "n", "i", "x" }, "<F5>", "<Cmd>write<CR><Cmd>!odin run .<CR>", {
    buffer = true,
    desc = "Run Odin",
})
