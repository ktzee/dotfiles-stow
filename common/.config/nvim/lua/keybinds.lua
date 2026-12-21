-- General shortcuts and buffer-local LSP actions. Ctrl-S saves and Ctrl-Q quits.
-- With a server attached, use gd for definitions and Space rn to rename.

vim.keymap.set("n", "Q", "<Nop>")
vim.keymap.set({ "n", "i" }, "<C-s>", "<Cmd>write<CR>", { desc = "Save" })
vim.keymap.set({ "n", "i" }, "<C-q>", "<Cmd>quit<CR>", { desc = "Quit" })

-- LSP servers are in lua/plugins/lsp-config.lua and reference highlights are in lua/autocmds.lua.
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("lsp-keymaps", { clear = true }),
    callback = function(event)
        local function map(keys, action, desc)
            vim.keymap.set("n", keys, action, { buffer = event.buf, desc = "LSP: " .. desc })
        end

        -- lua/plugins/telescope.lua sets up the pickers and general search shortcuts.
        local function picker(name)
            return function()
                require("telescope.builtin")[name]()
            end
        end
        map("gd", picker("lsp_definitions"), "Go to definition")
        map("od", "<Cmd>vsplit | lua vim.lsp.buf.definition()<CR>", "Definition in split")
        map("gr", picker("lsp_references"), "References")
        map("gI", picker("lsp_implementations"), "Implementations")
        map("<leader>D", picker("lsp_type_definitions"), "Type definition")
        map("<leader>ds", picker("lsp_document_symbols"), "Document symbols")
        map("<leader>ws", picker("lsp_dynamic_workspace_symbols"), "Workspace symbols")
        map("<leader>rn", vim.lsp.buf.rename, "Rename")
        map("<leader>ca", vim.lsp.buf.code_action, "Code action")
        map("gD", vim.lsp.buf.declaration, "Go to declaration")
    end,
})
