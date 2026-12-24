local function assign(name, classes, workspace)
	hl.window_rule({ name = name, match = { class = classes }, workspace = workspace .. " silent" })
end

assign("browsers", "firefox|google-chrome|Microsoft-edge", "2")
assign("messages", [[org\.telegram\.desktop|org\.mozilla\.Thunderbird|signal]], "3")
assign("secondary-browsers", "brave-browser|floorp", "name:q")
assign("game-launchers", [[steam|net\.lutris\.Lutris]], "name:s")

hl.window_rule({
	name = "obsidian",
	match = { class = "obsidian" },
	float = true,
	size = { "(monitor_w*0.9)", "(monitor_h*0.9)" },
	center = true,
})

local steam_games = [[steam_app_.*|deadlock\.exe]]
hl.window_rule({ name = "games", match = { class = steam_games }, content = "game" })
hl.window_rule({ name = "deadlock", match = { class = [[deadlock\.exe]] }, fullscreen = true })
hl.window_rule({ name = "guilty-gear", match = { title = "Guilty Gear -Strive-" }, content = "" })

local game_output = require("modules.monitors").game_output
if game_output then
	local placement = hl.window_rule({
		name = "steam-external",
		match = { class = steam_games },
		monitor = game_output,
		enabled = hl.get_monitor(game_output) ~= nil,
	})
	local function update_placement()
		placement:set_enabled(hl.get_monitor(game_output) ~= nil)
	end
	hl.on("hyprland.start", update_placement)
	hl.on("monitor.layout_changed", update_placement)
end

hl.window_rule({
	name = "poe-overlays",
	match = { class = "poe2-price-overlay|(?i:scalpel)" },
	float = true,
	no_shadow = true,
})
hl.window_rule({
	name = "poe-tools",
	match = { title = "Exiled Exchange 2|Awakened PoE Trade|Scalpel" },
	float = true,
	no_shadow = true,
})
hl.window_rule({
	name = "firefox-pip",
	match = { class = "firefox", title = "Picture-in-Picture" },
	float = true,
	pin = true,
})
hl.window_rule({
	name = "firefox-sharing",
	match = { class = "firefox", title = "Firefox — Sharing Indicator" },
	float = true,
})
hl.window_rule({
	name = "telegram-media",
	match = { class = [[org\.telegram\.desktop]], title = "Media viewer" },
	fullscreen = true,
})
hl.window_rule({
	name = "utilities",
	match = { class = "file-roller|pavucontrol" },
	float = true,
	center = true,
})
hl.window_rule({
	name = "file-dialogs",
	match = { title = "Open|Choose Files|Save As|Confirm to replace files|File Operation Progress" },
	float = true,
})
hl.window_rule({
	name = "chrome-file-dialogs",
	match = { class = "google-chrome", title = "Open Files?" },
	float = true,
})
hl.window_rule({ name = "fullscreen-media", match = { class = "firefox|mpv" }, idle_inhibit = "fullscreen" })
