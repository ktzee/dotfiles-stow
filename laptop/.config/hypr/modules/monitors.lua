local secondary = "eDP-1"
local primary = "HDMI-A-1"
hl.monitor({
	output = secondary,
	mode = "2560x1600@60",
	position = "1920x0",
	scale = "1.6",
	vrr = 0,
	supports_hdr = -1,
})
hl.monitor({ output = primary, mode = "1920x1080@144", position = "0x0", scale = "1", vrr = 0, supports_hdr = -1 })

return { primary = primary, secondary = secondary }
