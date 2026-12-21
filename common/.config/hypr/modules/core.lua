local machine = require("modules.machine")

hl.config({
	input = {
		kb_layout = "us",
		kb_variant = "",
		kb_model = "",
		kb_options = "grp:shifts_toggle,caps:backspace",
		kb_rules = "",
		follow_mouse = 1,
		sensitivity = 0,
		force_no_accel = 1,
	},
	-- Option to move cursor to newly changed workspace
	-- cursor = {
	-- 	no_warps = false,
	-- 	warp_on_change_workspace = 1,
	-- },
	render = {
		direct_scanout = machine.direct_scanout,
	},

	general = {
		gaps_in = 2,
		gaps_out = 0,
		border_size = 0,
		col = {
			active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
			inactive_border = "rgba(595959aa)",
		},
		layout = "dwindle",
	},

	decoration = {
		rounding = 0,
		blur = {
			enabled = false,
			variant = "drops",
		},
		-- wobble = {
		-- 	enabled = true,
		-- },
	},

	animations = {
		enabled = false,
	},

	dwindle = {
		force_split = 1,
		preserve_split = true,
	},

	misc = {
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		disable_autoreload = false,
	},

	ecosystem = {
		no_update_news = false,
	},

	debug = {
		disable_logs = false,
	},
})
