-- Automatic highlighting. Yank text to see the copied range flash.
-- Pause on a symbol to highlight references when the server supports it.

vim.api.nvim_create_autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
    callback = function()
        vim.hl.hl_op()
    end,
})

-- LSP servers are in lua/plugins/lsp-config.lua and shortcuts are in lua/keybinds.lua.
local highlights = vim.api.nvim_create_augroup("lsp-highlights", { clear = true })
vim.api.nvim_create_autocmd("LspAttach", {
    group = highlights,
    callback = function(event)
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if not client or not client:supports_method("textDocument/documentHighlight", event.buf) then
            return
        end

        vim.api.nvim_clear_autocmds({ group = highlights, buffer = event.buf })
        vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
            group = highlights,
            buffer = event.buf,
            callback = vim.lsp.buf.document_highlight,
        })
        vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
            group = highlights,
            buffer = event.buf,
            callback = vim.lsp.buf.clear_references,
        })
    end,
})
