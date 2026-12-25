-- Neovim にいる間は fcitx5 を keyboard-us に切り替え、skkeleton と衝突しないようにする。
-- 有効/無効(-c/-o)はグループ内の順序に依存するため、IM 名で直接切り替える。
local group = vim.api.nvim_create_augroup("FcitxControl", { clear = true })

local PLAIN_IM = "keyboard-us"

-- fcitx5-remote を実行し、成功したら出力(trim 済み)を返す。失敗したら nil。
local function fcitx5_remote(args)
	if vim.fn.executable("fcitx5-remote") == 0 then
		return nil
	end
	local cmd = { "fcitx5-remote" }
	vim.list_extend(cmd, args or {})
	local out = vim.fn.system(cmd)
	if vim.v.shell_error ~= 0 then
		return nil
	end
	return vim.trim(out)
end

-- Neovim の外で最後に使っていた IM 名。
-- 入力状態はウィンドウごとなので、FocusLost 時の復元は移動先に効き、端末側は keyboard-us のまま残ることがある。
-- その状態で戻ってきても終了時に復元できるよう、復元後も値を消さない。
local saved_im = nil

-- 現在の IM を保存して keyboard-us に切り替える
local function switch_to_plain()
	local current = fcitx5_remote({ "-n" })
	if current == nil or current == "" then
		return
	end
	if current ~= PLAIN_IM then
		saved_im = current
		fcitx5_remote({ "-s", PLAIN_IM })
	end
end

-- 保存しておいた IM に戻す
local function restore_im()
	if saved_im == nil or saved_im == "" or saved_im == PLAIN_IM then
		return
	end
	fcitx5_remote({ "-s", saved_im })
end

-- Neovim に入った時・フォーカスが戻ってきた時は keyboard-us にする
vim.api.nvim_create_autocmd({ "VimEnter", "VimResume", "FocusGained" }, {
	group = group,
	callback = switch_to_plain,
})

-- フォーカスが外れた時・Neovim から離れた時は元の IM に戻す
vim.api.nvim_create_autocmd({ "FocusLost", "VimSuspend", "VimLeave" }, {
	group = group,
	callback = restore_im,
})
