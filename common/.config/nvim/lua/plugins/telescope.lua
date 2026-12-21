-- Search files, buffers, commands and project text with Telescope.
-- Press Ctrl-P for files, Space fb for buffers or Space fg for live grep.
-- Space fk lists active mappings. Space ? opens lua/dotfiles/shortcuts.lua.

local use_fzf = vim.fn.executable("make") == 1

-- lua/keybinds.lua adds LSP pickers. lua/plugins/init.lua labels the find group
-- in which-key. lua/options.lua sets the leader and icon preference.
return {
    "nvim-telescope/telescope.nvim",
    dependencies = {
        "nvim-lua/plenary.nvim",
        { "nvim-telescope/telescope-fzf-native.nvim", build = "make", cond = use_fzf },
        "nvim-telescope/telescope-ui-select.nvim",
        { "nvim-tree/nvim-web-devicons", enabled = vim.g.have_nerd_font },
    },
    keys = {
        { "<leader>?", function() require("dotfiles.shortcuts")() end, desc = "Shortcut guide" },
        { "<leader>fk", "<Cmd>Telescope keymaps<CR>", desc = "Find key mappings" },
        { "<C-k>", "<Cmd>Telescope commands<CR>", desc = "Neovim commands" },
        { "<C-p>", "<Cmd>Telescope find_files<CR>", desc = "Find file" },
        { "<C-S-p>", "<Cmd>Telescope buffers<CR>", desc = "Find buffers" },
        { "<leader>ff", "<Cmd>Telescope find_files<CR>", desc = "Find file" },
        { "<leader>fb", "<Cmd>Telescope buffers<CR>", desc = "Find buffers" },
        { "<leader>fw", "<Cmd>Telescope grep_string<CR>", desc = "Grep word under cursor" },
        { "<leader>fg", "<Cmd>Telescope live_grep<CR>", desc = "Live grep" },
    },
    cmd = "Telescope",
    init = function()
        -- A code action can open a selection menu before the first picker.
        local select = vim.ui.select
        vim.ui.select = function(...)
            vim.ui.select = select
            require("lazy").load({ plugins = { "telescope.nvim" } })
            return vim.ui.select(...)
        end
    end,
    config = function()
        local telescope = require("telescope")
        telescope.setup({})
        telescope.load_extension("ui-select")
        if use_fzf then
            telescope.load_extension("fzf")
        end
    end,
}
