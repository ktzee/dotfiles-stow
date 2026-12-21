-- Small plugin specs for Git signs, key hints, TODOs and formatting on save.
-- Add simple plugins here. Give larger setups their own file in lua/plugins/.

return {
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        cmd = "Gitsigns",
        opts = {
            signs = {
                add = { text = "+" },
                change = { text = "~" },
                delete = { text = "_" },
                topdelete = { text = "‾" },
                changedelete = { text = "~" },
            },
        },
    },
    -- This group labels the search mappings in lua/plugins/telescope.lua.
    -- lua/options.lua sets the leader key.
    {
        "folke/which-key.nvim",
        event = "VimEnter",
        opts = { spec = { { "<leader>f", group = "find" } } },
    },
    {
        "folke/todo-comments.nvim",
        event = { "BufReadPost", "BufNewFile" },
        cmd = { "TodoQuickFix", "TodoLocList", "TodoTelescope" },
        dependencies = { "nvim-lua/plenary.nvim" },
        opts = { signs = false },
    },
    -- Use :ConformInfo to check formatters. Fallback servers are enabled in lua/plugins/lsp-config.lua.
    -- lua/dotfiles/health.lua reads the formatter list from Conform.
    {
        "stevearc/conform.nvim",
        event = "BufWritePre",
        cmd = "ConformInfo",
        opts = {
            format_on_save = { timeout_ms = 500, lsp_format = "fallback" },
            formatters_by_ft = {
                lua = { "stylua" },
                python = { "isort", "black" },
                go = { "goimports", "gofumpt", "golines" },
                javascript = { "prettier" },
                html = { "rustywind", "prettier" },
                json = { "jq" },
                svelte = { "prettier", "rustywind" },
                c = { "clang-format" },
                odin = { "odinfmt" },
            },
        },
    },
}
