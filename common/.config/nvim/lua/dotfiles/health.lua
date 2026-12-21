-- Run :checkhealth dotfiles on either workstation to check external tools.
-- Installation hints target Arch and CachyOS. Nothing is installed by this check.

local health = vim.health
local packages = {
    cc = "gcc",
    clangd = "clang",
    ["clang-format"] = "clang",
    rg = "ripgrep",
    ["tree-sitter"] = "tree-sitter-cli",
    ["vscode-html-language-server"] = "vscode-html-languageserver",
    black = "python-black",
    isort = "python-isort",
    goimports = "go-tools",
}

for _, name in ipairs({
    "git", "make", "odin", "curl", "tar", "gopls", "lua-language-server",
    "ols", "gofumpt", "jq", "odinfmt", "prettier", "stylua",
}) do
    packages[name] = name
end

local function advice(tool)
    if packages[tool] then
        return "sudo pacman -S --needed " .. packages[tool]
    elseif tool == "golines" then
        return "go install github.com/golangci/golines@latest"
    elseif tool == "rustywind" then
        return "cargo install rustywind"
    end
    return "Install " .. tool .. " and make sure Neovim can find it on PATH."
end

local function check_tool(tool, purpose)
    local label = tool == purpose and tool or tool .. " (" .. purpose .. ")"
    local path = vim.fn.exepath(tool)
    if path == "" then
        health.warn(label .. " missing from PATH", advice(tool))
        return false
    end
    health.ok(label .. " " .. path)
    return true
end

-- lua/plugins/treesitter.lua installs the parsers in lua/config/parsers.lua.
local function treesitter()
    health.start("Tree-sitter")
    check_tool("curl", "parser downloads")
    check_tool("tar", "parser extraction")
    check_tool("cc", "parser builds")
    if check_tool("tree-sitter", "parser builds") then
        local ok, result = pcall(vim.system, { "tree-sitter", "--version" }, { text = true })
        local output = ok and result:wait(2000)
        local version = output and vim.version.parse(output.stdout or "")
        if not version or output.code ~= 0 then
            health.warn("Could not verify the Tree-sitter CLI version", "Run tree-sitter --version.")
        elseif version < vim.version.parse("0.26.1") then
            health.warn("Tree-sitter CLI " .. tostring(version) .. " is too old", "Upgrade tree-sitter-cli to 0.26.1 or newer.")
        end
    end

    for _, lang in ipairs(require("config.parsers")) do
        local ok, loaded = pcall(vim.treesitter.language.add, lang)
        if ok and loaded then
            health.ok(lang .. " parser")
        else
            health.warn(lang .. " parser missing or incompatible", "Run :TSInstall! " .. lang .. " and reopen the buffer.")
        end
    end
end

-- lua/plugins/lsp-config.lua enables these servers. Some use a function as their command.
local function servers()
    health.start("Language servers")
    local configs = vim.lsp.get_configs({ enabled = true })
    table.sort(configs, function(a, b) return a.name < b.name end)
    if #configs == 0 then
        health.warn("No enabled servers found", "Check :checkhealth vim.lsp and lua/plugins/lsp-config.lua.")
    end
    for _, config in ipairs(configs) do
        if type(config.cmd) == "table" then
            check_tool(config.cmd[1], config.name)
        elseif config.name == "gdscript" then
            local port = vim.env.GDScript_Port or "6005"
            health.info("GDScript uses the Godot editor at 127.0.0.1:" .. port .. " (connection not tested).")
        elseif config.name == "html" then
            local cmd = "vscode-html-language-server"
            local root = vim.fs.root(vim.fn.getcwd(), config.root_markers)
            local path = root and vim.fs.joinpath(root, "node_modules", ".bin", cmd)
            if path and vim.fn.executable(path) == 1 then
                health.ok("HTML server " .. path)
            else
                check_tool(cmd, "HTML")
            end
        else
            health.info(config.name .. " uses a custom launch function. Check :checkhealth vim.lsp.")
        end
    end
end

-- lua/plugins/init.lua defines the formatters used on save.
local function formatters()
    health.start("Formatters")
    local ok, conform = pcall(require, "conform")
    if not ok then
        health.error("Conform is unavailable", "Run :Lazy restore and restart Neovim.")
        return
    end
    health.info("Project tools can vary by buffer. Use :ConformInfo in the target file.")
    for _, fmt in ipairs(conform.list_all_formatters()) do
        if fmt.available then
            health.ok(fmt.name .. " available")
        elseif fmt.error or vim.fn.executable(fmt.command) == 1 then
            health.warn(fmt.name .. " unavailable", fmt.available_msg or "Check :ConformInfo.")
        else
            health.warn(fmt.name .. " missing", advice(fmt.name))
        end
    end
end

local function check()
    health.start("Workstation tools")
    check_tool("git", "lazy.nvim and Gitsigns")
    -- lua/plugins/telescope.lua uses make for fzf-native and rg for live grep.
    check_tool("make", "Telescope fzf-native build")
    check_tool("rg", "Telescope live grep")
    check_tool("odin", "F5 in Odin buffers")
    treesitter()
    servers()
    formatters()
end

return { check = check }
