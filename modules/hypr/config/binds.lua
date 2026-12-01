-- アプリショートカット
hl.bind("SUPER + C", hl.dsp.window.close())
hl.bind("SUPER + N", hl.dsp.exit())
hl.bind("SUPER + P", hl.dsp.window.pseudo())
hl.bind("SUPER + V", hl.dsp.window.float())
hl.bind("SUPER + Q", hl.dsp.exec_cmd("ghostty"))
hl.bind("SUPER + R", hl.dsp.exec_cmd("wofi --show drun"))
hl.bind("SUPER + E", hl.dsp.exec_cmd("thunar"))
hl.bind("SUPER + B", hl.dsp.exec_cmd("brave"))
hl.bind("SUPER + SHIFT + B", hl.dsp.exec_cmd("firefox"))
hl.bind("SUPER + M", hl.dsp.exec_cmd("missioncenter"))
hl.bind("SUPER + X", hl.dsp.exec_cmd("wlogout"))
hl.bind("SUPER + SHIFT + J", hl.dsp.layout("togglesplit"))
-- スタートメニュー（長押しで表示 / 短押しでトグル）
hl.bind("SUPER + U", hl.dsp.global("uindows:startmenu-hold"))

-- 機能ショートカット

-- 移動用ショートカット
hl.bind("SUPER + H", hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + L", hl.dsp.focus({ direction = "right" }))
hl.bind("SUPER + K", hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + J", hl.dsp.focus({ direction = "down" }))

-- workspaceのショートカット
-- モニタ割り当て (desktop/laptop共通: 1~10: main / 11~20: sub / 21: main(Discord) / 22: sub(Discord))
-- laptop で sunshine-toggle が ON の間は sub = HEADLESS-1
local f = io.open("/etc/hostname")
local host = f and f:read("*l") or ""
if f then
	f:close()
end
local monitors = {
	laptop = { main = "eDP-1", sub = "HDMI-A-1" },
	desktop = { main = "HDMI-A-1", sub = "HDMI-A-2" },
}
local m = monitors[host]
if m then
	-- Sunshine の仮想ディスプレイ(HEADLESS-1)がある間は、それをサブ画面として扱う
	local headless = "HEADLESS-1"
	local sub_ws = { 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 22 } -- 22: Discord(sub)
	local function set_sub_rules(mon)
		for _, i in ipairs(sub_ws) do
			hl.workspace_rule({ workspace = tostring(i), monitor = mon, default = (i == 11) })
		end
	end

	for i = 1, 10 do
		hl.workspace_rule({ workspace = tostring(i), monitor = m.main, default = (i == 1) })
	end
	-- Discord用
	hl.workspace_rule({ workspace = "21", monitor = m.main })
	-- 設定の再読み込み時に HEADLESS-1 があれば、そのままサブ扱いを続ける
	set_sub_rules(hl.get_monitor(headless) and headless or m.sub)

	-- sunshine-toggle から `hyprctl eval 'UindowsSunshineSub(true|false)'` で呼ぶ
	-- true: サブ用WSを HEADLESS-1 へ / false: m.sub (繋がっていなければ main) へ戻す
	function UindowsSunshineSub(on)
		local target = on and headless or m.sub
		set_sub_rules(target)

		local dest = target
		if not hl.get_monitor(dest) then
			if on then
				-- HEADLESS-1 はまだ無い: 作成時に Hyprland が上の割り当てどおり移す
				return
			end
			dest = m.main
		end

		local active = hl.get_active_monitor()
		local prev = active and active.name
		for _, i in ipairs(sub_ws) do
			local ws = hl.get_workspace(tostring(i))
			if ws and not (ws.monitor and ws.monitor.name == dest) then
				hl.dispatch(hl.dsp.workspace.move({ workspace = tostring(i), monitor = dest }))
			end
		end
		-- 移動でフォーカスが仮想ディスプレイ側へ持っていかれたら元の画面へ戻す
		if prev and prev ~= dest and prev ~= headless and hl.get_monitor(prev) then
			hl.dispatch(hl.dsp.focus({ monitor = prev }))
		end
	end
end

-- 1~10 (Super+{1..0}) / 11~20 (Super+Ctrl+{1..0})
for i = 1, 10 do
	local key = i % 10
	hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
	hl.bind("SUPER + CTRL + " .. key, hl.dsp.focus({ workspace = i + 10 }))
	hl.bind("SUPER + CTRL + SHIFT + " .. key, hl.dsp.window.move({ workspace = i + 10 }))
end
-- Discord: 21 (Super+D, main) / 22 (Super+Ctrl+D, sub)
hl.bind("SUPER + D", hl.dsp.focus({ workspace = 21 }))
hl.bind("SUPER + SHIFT + D", hl.dsp.window.move({ workspace = 21 }))
hl.bind("SUPER + CTRL + D", hl.dsp.focus({ workspace = 22 }))
hl.bind("SUPER + CTRL + SHIFT + D", hl.dsp.window.move({ workspace = 22 }))

-- Sunshine (laptopのみ): 仮想ディスプレイ+配信の ON/OFF
if host == "laptop" then
	hl.bind("SUPER + G", hl.dsp.exec_cmd("sunshine-toggle"))
end

-- スペシャルワークスペース
hl.bind("SUPER + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- マウスホイール（相対ワークスペース移動）
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- マウスドラッグ
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
