-- Enables language servers by filetype using nvim-lspconfig.
-- Install the server separately, add its config name below and check :checkhealth vim.lsp.

-- See lua/keybinds.lua for actions, lua/autocmds.lua for highlights and lua/completion.lua
-- for completion. lua/plugins/init.lua configures Conform’s LSP fallback.
-- lua/dotfiles/health.lua checks enabled servers with :checkhealth dotfiles.
return {
    "neovim/nvim-lspconfig",
    config = function()
        vim.lsp.enable({ "clangd", "lua_ls", "html", "gopls", "ols", "gdscript" })
    end,
}
