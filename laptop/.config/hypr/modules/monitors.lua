local secondary = "eDP-1"
local primary = "HDMI-A-1"
hl.monitor({
	output = secondary,
	mode = "2560x1600@60",
	position = "1920x0",
	scale = "1.6",
	vrr = 2,
	supports_hdr = -1,
})
hl.monitor({ output = primary, mode = "1920x1080@144", position = "0x0", scale = "1", vrr = 0, supports_hdr = -1 })

local function update_xwayland_scaling()
	local docked = hl.get_monitor(primary) ~= nil
	if hl.get_config("xwayland.force_zero_scaling") ~= docked then
		hl.config({ xwayland = { force_zero_scaling = docked } })
	end
end

-- Workspace assignments don't set the X11 primary output.
local function set_x11_primary()
	local output = hl.get_monitor(primary) and primary or secondary
	hl.exec_cmd("xrandr --output " .. output .. " --primary")
end

local function update_xwayland()
	update_xwayland_scaling()
	-- Give XWayland time to publish the new outputs after docking.
	hl.timer(set_x11_primary, { timeout = 500, type = "oneshot" })
end

update_xwayland_scaling()
hl.on("hyprland.start", update_xwayland)
hl.on("monitor.layout_changed", update_xwayland)

return { primary = primary, secondary = secondary, game_output = primary, backlight = secondary }
