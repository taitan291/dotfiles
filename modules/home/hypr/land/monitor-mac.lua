-- 仮想ディスプレイは使わず eDP-1 をメインにして、外部出力はすべてミラーする。
-- 外部出力が無い時は sunshine-toggle auto が eDP-1 をそのまま配信する
hl.monitor({
	output = "eDP-1",
	mode = "1920x1200@60",
	position = "0x0",
	scale = 1,
})

hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	mirror = "eDP-1",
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
