local primary = "DP-1"
local secondary = "DP-2"
local tertiary = "HDMI-A-2"
hl.monitor({
	output = primary,
	mode = "2560x1440@239.97",
	position = "0x0",
	scale = "1",
	vrr = 0,
	supports_hdr = -1,
})
hl.monitor({ output = secondary, mode = "2560x1440@120", position = "0x-1440", scale = "1", vrr = 0, supports_hdr = -1 })
hl.monitor({
	output = tertiary,
	mode = "2560x1440@120",
	position = "2560x-720",
	scale = "1",
	transform = 3,
})

return { primary = primary, secondary = secondary, tertiary = tertiary }
