-- Workstation startup. Neovim loads these modules in order.
-- Keep options first so plugins see the leader keys. Add plugins under lua/plugins/.

require("options")
require("autocmds")
require("completion")
-- lazy.nvim starts in lua/config/lazy.lua and imports lua/plugins/*.lua.
require("config.lazy")
require("keybinds")
