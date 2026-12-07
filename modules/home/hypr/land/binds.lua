-- アプリショートカット
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + N", hl.dsp.exit())
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + V", hl.dsp.window.float())
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd("ghostty"))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("wofi --show drun"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("thunar"))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("brave"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("firefox"))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("missioncenter"))
hl.bind(mainMod .. " + X", hl.dsp.exec_cmd("wlogout"))
-- スタートメニュー（長押しで表示 / 短押しでトグル）
hl.bind(mainMod .. " + U", hl.dsp.global("uindows:startmenu-hold"))

-- 機能ショートカット

-- 移動用ショートカット
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))
-- 現在のワークスペースを隣のモニターへ移動
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.workspace.move({ monitor = "l" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.workspace.move({ monitor = "r" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.workspace.move({ monitor = "u" }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.workspace.move({ monitor = "d" }))

local f = io.open("/etc/hostname")
local host = f and f:read("*l") or ""
if f then
	f:close()
end
local monitors = {
	laptop = { main = "eDP-1", sub = "HDMI-A-1" },
	desktop = { main = "DP-2", sub = "HDMI-A-1" },
}
local m = monitors[host]
if m then
	-- Sunshine の仮想ディスプレイ(HEADLESS-1)がある間は、それをサブ画面として扱う
	local headless = "HEADLESS-1"
	local sub_ws = { 11, 12, 13, 14, 15, 16, 17, 18, 19, 20 }
	local function set_sub_rules(mon)
		for _, i in ipairs(sub_ws) do
			hl.workspace_rule({ workspace = tostring(i), monitor = mon, default = (i == 11) })
		end
	end

	for i = 1, 10 do
		hl.workspace_rule({ workspace = tostring(i), monitor = m.main, default = (i == 1) })
	end
	-- 21 (Discord) はモニター固定なし: Super+Shift+{H,L,J,K} で main/sub どちらへも移せる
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
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
	hl.bind(mainMod .. " + CTRL + " .. key, hl.dsp.focus({ workspace = i + 10 }))
	hl.bind(mainMod .. " + CTRL + SHIFT + " .. key, hl.dsp.window.move({ workspace = i + 10 }))
end
-- Discord: 21 (Super+D)
hl.bind(mainMod .. " + D", hl.dsp.focus({ workspace = 21 }))
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.window.move({ workspace = 21 }))

-- Sunshine (laptop / mac): 仮想ディスプレイ+配信の ON/OFF
if host == "laptop" or host == "mac" then
	hl.bind(mainMod .. " + G", hl.dsp.exec_cmd("sunshine-toggle"))
end

-- スペシャルワークスペース
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- マウスホイール（相対ワークスペース移動）
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- マウスドラッグ
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
