-- Editing helpers, trailing whitespace highlights, icons and the status line.
-- Type saiw) to wrap a word in parentheses or sd) to remove them.

return {
    "echasnovski/mini.nvim",
    config = function()
        require("mini.ai").setup({ n_lines = 500 })
        require("mini.surround").setup()
        require("mini.trailspace").setup()
        require("mini.pairs").setup()
        require("mini.icons").setup()

        -- lua/options.lua sets have_nerd_font and hides the built-in mode indicator.
        local statusline = require("mini.statusline")
        statusline.setup({ use_icons = vim.g.have_nerd_font })
        statusline.section_location = function()
            return "%2l:%-2v"
        end
    end,
}
