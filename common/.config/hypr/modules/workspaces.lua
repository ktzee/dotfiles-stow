local monitors = require("modules.monitors")

local function assign(output, workspaces)
	for _, workspace in ipairs(workspaces) do
		hl.workspace_rule({ workspace = workspace, no_rounding = true, monitor = output })
	end
end

assign(monitors.primary, { "1", "2", "3", "4", "5" })
assign(monitors.secondary, { "name:q", "name:w" })
assign(monitors.tertiary or monitors.secondary, { "name:e", "name:r" })
assign(monitors.primary, { "name:a", "name:s" })

if require("modules.machine").monocle_scratchpad then
	hl.workspace_rule({
		workspace = "special:scratchpad",
		layout = "monocle",
		gaps_in = 5,
		gaps_out = 20,
		no_border = true,
		no_rounding = true,
	})
end
