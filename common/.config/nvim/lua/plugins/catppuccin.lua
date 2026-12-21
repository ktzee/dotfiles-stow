-- Loads the workstation colorscheme before other plugins.
-- Try :colorscheme catppuccin-latte or change the name below to keep it.

return {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
        vim.cmd.colorscheme("catppuccin")
    end,
}
