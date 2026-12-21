-- Space ? opens this guide through lua/plugins/telescope.lua.
-- Add rows as { keys, description, help tag }. Enter opens help without running the command.

local sections = {
    -- lua/completion.lua
    { "Autocompletion", "Insert mode, snippets and documentation", {
        { "Ctrl-Space", "Trigger completion", "ins-completion" },
        { "Ctrl-N / Ctrl-P", "Next / previous suggestion and documentation", "popupmenu-keys" },
        { "Ctrl-Y", "Accept selected or first suggestion", "complete_CTRL-Y" },
        { "Ctrl-E", "Dismiss suggestions", "complete_CTRL-E" },
        { "Tab / Shift-Tab", "Next / previous snippet field", "vim.snippet.jump()" },
        { "Ctrl-X Ctrl-F", "Complete a file path", "i_CTRL-X_CTRL-F" },
        { "Ctrl-X Ctrl-L", "Complete a whole line", "i_CTRL-X_CTRL-L" },
        { "Ctrl-X Ctrl-O", "Request omnifunc completion (LSP)", "i_CTRL-X_CTRL-O" },
        { "K (Normal)", "Show hover documentation", "vim.lsp.buf.hover()" },
    } },
    -- lua/plugins/treesitter.lua
    { "Tree-sitter", "Syntax nodes, highlighting and parsers", {
        { "]n / [n", "Select next / previous node (Visual)", "v_]n" },
        { "]N / [N", "Extend to next / previous node (Visual)", "v_]N" },
        { ":InspectTree", "Browse the syntax tree", ":InspectTree" },
        { ":Inspect", "Inspect highlights under the cursor", ":Inspect" },
        { ":TSContext toggle", "Toggle enclosing code context", "nvim-treesitter-context-commands" },
        { ":TSInstall <lang>", "Install a language parser", ":TSInstall" },
        { ":TSUpdate", "Update installed parsers", ":TSUpdate" },
    } },
    -- lua/plugins/telescope.lua
    { "Search files and text", "Telescope, buffers, commands and mappings", {
        { "Space ff / Ctrl-P", "Find files", "telescope.builtin.find_files()" },
        { "Space fb / Ctrl-Shift-P", "Find buffers", "telescope.builtin.buffers()" },
        { "Space fg", "Live grep across files", "telescope.builtin.live_grep()" },
        { "Space fw", "Grep the word under the cursor", "telescope.builtin.grep_string()" },
        { "Ctrl-K", "Search commands", "telescope.builtin.commands()" },
        { "Space fk", "Search active key mappings", "telescope.builtin.keymaps()" },
    } },
    -- lua/keybinds.lua and lua/plugins/lsp-config.lua
    { "Language servers", "LSP navigation, symbols and refactoring", {
        { "gd", "Go to definition", "vim.lsp.buf.definition()" },
        { "od", "Open definition in a vertical split", "vim.lsp.buf.definition()" },
        { "gD", "Go to declaration", "vim.lsp.buf.declaration()" },
        { "gr", "Find references", "vim.lsp.buf.references()" },
        { "gI", "Find implementations", "vim.lsp.buf.implementation()" },
        { "Space D", "Find type definition", "vim.lsp.buf.type_definition()" },
        { "Space ds", "Search document symbols", "vim.lsp.buf.document_symbol()" },
        { "Space ws", "Search workspace symbols", "vim.lsp.buf.workspace_symbol()" },
        { "Space rn", "Rename symbol", "vim.lsp.buf.rename()" },
        { "Space ca", "Show code actions", "vim.lsp.buf.code_action()" },
        { "K", "Show hover documentation", "vim.lsp.buf.hover()" },
    } },
    { "Diagnostics", "Errors, warnings and quickfix", {
        { "]d / [d", "Next / previous diagnostic", "vim.diagnostic.jump()" },
        { "Ctrl-W d", "Show diagnostics under the cursor", "vim.diagnostic.open_float()" },
        { ":copen", "Open the quickfix list", ":copen" },
        { "]q / [q", "Next / previous quickfix entry", "]q" },
        { ":cclose", "Close the quickfix list", ":cclose" },
    } },
    -- lua/keybinds.lua, lua/plugins/mini.lua and after/ftplugin/odin.lua
    { "Editing", "Save, comment, surround, Markdown and Odin", {
        { "Ctrl-S", "Save (Normal or Insert)", ":write" },
        { "Ctrl-Q", "Quit window (Normal or Insert)", ":quit" },
        { "gcc", "Toggle comment on current line", "gcc" },
        { "gc", "Comment a selection or motion", "gc" },
        { "saiw)", "Wrap the current word in parentheses", "MiniSurround" },
        { "sd)", "Remove surrounding parentheses", "MiniSurround" },
        { "an / in + object", "Around / inside the next text object", "MiniAi-default-an-in" },
        { ":Markview toggle", "Toggle Markdown rendering", "markview.nvim-commands" },
        { "F5 (Odin)", "Save and run odin run . in the working directory", ":!" },
    } },
    { "Windows and buffers", "Splits, focus and jump history", {
        { "Ctrl-W v", "Split vertically", "CTRL-W_v" },
        { "Ctrl-W s", "Split horizontally", "CTRL-W_s" },
        { "Ctrl-W h/j/k/l", "Focus left / down / up / right", "window-move-cursor" },
        { "Ctrl-W =", "Equalize window sizes", "CTRL-W_=" },
        { "Ctrl-W o", "Close other windows", "CTRL-W_o" },
        { ":bnext / :bprevious", "Next / previous buffer", ":bnext" },
        { "Ctrl-O / Ctrl-I", "Jump backward / forward", "jumplist" },
    } },
}

local function show(section)
    local actions = require("telescope.actions")
    local state = require("telescope.actions.state")
    local opts = require("telescope.themes").get_dropdown({ previewer = false })
    require("telescope.pickers").new(opts, {
        prompt_title = section and (section[1] .. " · Enter for help · Ctrl-O back") or "Shortcut guide · Choose a section",
        finder = require("telescope.finders").new_table({
            results = section and section[3] or sections,
            entry_maker = function(row)
                local text = string.format("%-24s %s", row[1], row[2])
                return { value = row, display = text, ordinal = text }
            end,
        }),
        sorter = require("telescope.config").values.generic_sorter(opts),
        attach_mappings = function(buf, map)
            local function leave(callback)
                actions.close(buf)
                vim.schedule(callback)
            end
            if section then
                map({ "i", "n" }, "<C-o>", function()
                    leave(show)
                end)
            end
            actions.select_default:replace(function()
                local entry = state.get_selected_entry()
                if not entry then
                    return
                end
                leave(function()
                    if section then
                        vim.cmd.help(entry.value[3])
                    else
                        show(entry.value)
                    end
                end)
            end)
            return true
        end,
    }):find()
end

return show
