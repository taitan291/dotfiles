hl.monitor({
	output = "DP-2",
	mode = "1920x1080@60",
	position = "auto",
	scale = 1,
})

hl.monitor({
	output = "HDMI-A-1",
	mode = "1920x1080@60",
	position = "auto-right",
	scale = 1,
})

hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto-right",
	scale = 1,
})

hl.config({
	xwayland = {
		force_zero_scaling = true,
	},
})
