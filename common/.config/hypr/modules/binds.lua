local mainMod = "SUPER"

hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("whisrs toggle"))
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("alacritty"))
hl.bind(mainMod .. " + SHIFT + c", hl.dsp.window.close())
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"))
hl.bind(mainMod .. " + B", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + f", hl.dsp.window.float({ action = "toggle" }))

hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }))

for i = 1, 6 do
	local key = i % 6
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

for _, key in ipairs({ "q", "w", "e", "r", "a", "s" }) do
	local workspace = "name:" .. key
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = workspace }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }))
end
hl.bind(mainMod .. " + grave", hl.dsp.workspace.toggle_special("scratchpad"))
hl.bind(mainMod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:scratchpad" }))
if require("modules.machine").cycle_layout then
	hl.bind(mainMod .. " + t", hl.dsp.layout("cyclenext"))
end

hl.bind("CONTROL + ALT + right", hl.dsp.focus({ workspace = "m+1" }))
hl.bind("CONTROL + ALT + left", hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mainMod .. "+ TAB", hl.dsp.focus({ workspace = "m+1" }))
hl.bind("ALT + TAB", hl.dsp.window.cycle_next())
hl.bind("ALT + SHIFT + TAB", hl.dsp.window.cycle_next({ prev = true }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

local function screenshot(mode)
	return hl.dsp.exec_cmd("noctalia msg screenshot-" .. mode .. " --save-to-file --directory ~/Pictures/Screenshots/")
end
hl.bind("Print", screenshot("fullscreen"))
hl.bind(mainMod .. " + code:51", screenshot("window"))
hl.bind(mainMod .. " + SHIFT + Print", screenshot("region"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeating = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))
local backlight = require("modules.monitors").backlight
if backlight then
	hl.bind(
		"XF86MonBrightnessUp",
		hl.dsp.exec_cmd("noctalia msg brightness-up " .. backlight .. " 10"),
		{ repeating = true }
	)
	hl.bind(
		"XF86MonBrightnessDown",
		hl.dsp.exec_cmd("noctalia msg brightness-down " .. backlight .. " 10"),
		{ repeating = true }
	)
end
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))

local function lock_session()
	hl.exec_cmd("hyprctl switchxkblayout all 0")
	hl.exec_cmd("noctalia msg media pause")
	hl.exec_cmd("noctalia msg session lock")
end

hl.bind("CONTROL + ALT + L", lock_session)
hl.bind("SUPER + escape", hl.dsp.submap("logout"))

hl.on("keybinds.submap", function(name)
	if name == "logout" then
		hl.notification.create({
			text = "c - reload\ne - exit\nr - reboot\ns - suspend\nS - poweroff\nl - lock",
			timeout = 4500,
			color = "rgb(34E2E2)",
			font_size = 18,
		})
	end
end)

hl.define_submap("logout", function()
	local function leave_menu()
		hl.dispatch(hl.dsp.submap("reset"))
		hl.exec_cmd("hyprctl dismissnotify")
	end

	local function action(key, callback)
		hl.bind(key, function()
			leave_menu()
			callback()
		end)
	end

	action("C", function()
		hl.exec_cmd("hyprctl reload")
	end)
	action("E", function()
		hl.dispatch(hl.dsp.exit())
	end)
	action("S", function()
		hl.exec_cmd("noctalia msg session lock-and-suspend")
	end)
	action("R", function()
		hl.exec_cmd("systemctl reboot")
	end)
	action("SHIFT + S", function()
		hl.exec_cmd("systemctl poweroff -i")
	end)
	action("L", lock_session)
	hl.bind("escape", leave_menu)
	hl.bind("Return", leave_menu)
end)
