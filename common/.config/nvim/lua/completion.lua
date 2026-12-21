-- Native autocomplete and documentation. Ctrl-Y accepts the first suggestion
-- or your selection. Press Space ? in Normal mode for help.

vim.opt.autocomplete = true
vim.opt.autocompletedelay = 80
vim.opt.completeopt = { "menu", "menuone", "noselect", "popup", "fuzzy" }
vim.opt.complete = { ".", "w", "b" }

local group = vim.api.nvim_create_augroup("native-completion", { clear = true })

-- lua/plugins/lsp-config.lua enables the servers. Use only LSP candidates
-- while attached so buffer words don't duplicate server suggestions.
vim.api.nvim_create_autocmd("LspAttach", {
    group = group,
    callback = function(event)
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client:supports_method("textDocument/completion", event.buf) then
            vim.bo[event.buf].complete = "o"
            vim.lsp.completion.enable(true, client.id, event.buf, { autotrigger = true })
        end
    end,
})

vim.api.nvim_create_autocmd("LspDetach", {
    group = group,
    callback = function(event)
        for _, client in ipairs(vim.lsp.get_clients({ bufnr = event.buf, method = "textDocument/completion" })) do
            if client.id ~= event.data.client_id then
                return
            end
        end
        vim.bo[event.buf].complete = vim.go.complete
    end,
})

vim.keymap.set("i", "<C-Space>", function()
    return vim.bo.complete == "o" and "<C-x><C-o>" or "<C-n>"
end, { expr = true, desc = "Trigger completion" })

-- Automatic suggestions open without a selection. Keep native Ctrl-Y outside the menu.
vim.keymap.set("i", "<C-y>", function()
    if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected == -1 then
        return "<C-n><C-y>"
    end
    return "<C-y>"
end, { expr = true, desc = "Accept selected or first suggestion" })

-- lua/plugins/telescope.lua supplies the searchable vim.ui.select picker.
vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "TelescopePrompt",
    callback = function(event)
        vim.bo[event.buf].autocomplete = false
    end,
})
