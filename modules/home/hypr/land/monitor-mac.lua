-- eDP-1 は故障しているので、HEADLESS-1 をメインにして外部出力はすべてミラーする
hl.monitor({
	output = "eDP-1",
	disabled = true,
})

hl.monitor({
	output = "HEADLESS-1",
	mode = "1770x1230@60",
	position = "0x0",
	scale = 1,
})

hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	mirror = "HEADLESS-1",
	scale = 1,
})

hl.config({
	xwayland = {
		force_zero_scaling = true,
	},
})

-- sunshine.service が WAYLAND_DISPLAY を受け取れるよう、先に systemd へ渡す
hl.on("hyprland.start", function()
	hl.exec_cmd("sh -c 'systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP; sunshine-toggle auto'")
end)
