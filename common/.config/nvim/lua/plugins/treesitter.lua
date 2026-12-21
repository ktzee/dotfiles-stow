-- Tree-sitter highlighting, indentation and enclosing code context.
-- With the tree-sitter CLI installed, add parsers to lua/config/parsers.lua and restart.
-- Use :InspectTree to check the current buffer and :TSUpdate to update parsers.

-- Skip automatic highlighting, indentation and context above 1 MiB.
local function small_buffer(buf)
    local lines = vim.api.nvim_buf_line_count(buf)
    return vim.api.nvim_buf_get_offset(buf, lines) <= 1024 * 1024
end

return {
    -- lua/dotfiles/health.lua checks the same list from lua/config/parsers.lua.
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            -- Avoid loading the installer and parser registry on a normal launch.
            local ts = require("nvim-treesitter")
            local installed = ts.get_installed("parsers")
            local missing = vim.tbl_filter(function(lang)
                return not vim.list_contains(installed, lang)
            end, require("config.parsers"))
            if #missing > 0 and vim.fn.executable("tree-sitter") == 1 then
                ts.install(missing)
            end

            vim.api.nvim_create_autocmd("FileType", {
                callback = function(event)
                    if not small_buffer(event.buf) then
                        -- Built-in filetype plugins may already have started highlighting.
                        vim.treesitter.stop(event.buf)
                        return
                    end
                    local lang = vim.treesitter.language.get_lang(event.match)
                    if lang and vim.treesitter.language.add(lang) then
                        vim.treesitter.start(event.buf, lang)
                        if vim.treesitter.query.get(lang, "indents") then
                            vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                        end
                    end
                end,
            })
        end,
    },
    {
        "nvim-treesitter/nvim-treesitter-context",
        main = "treesitter-context",
        opts = { on_attach = small_buffer },
    },
}
