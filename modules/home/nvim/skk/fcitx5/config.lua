local group = vim.api.nvim_create_augroup("FcitxControl", { clear = true })

-- fcitx5-remote の出力: 0=fcitx5が起動していない, 1=無効, 2=有効
local function fcitx5_state()
	if vim.fn.executable("fcitx5-remote") == 0 then
		return 0
	end
	local out = vim.fn.system({ "fcitx5-remote" })
	if vim.v.shell_error ~= 0 then
		return 0
	end
	return tonumber(vim.trim(out)) or 0
end

-- Neovimに入る直前(または戻ってきた時)にfcitx5が有効だったか
local fcitx5_was_active = false

-- fcitx5を一時的にオフにする(プロセスは停止しない)
local function suspend_fcitx5()
	fcitx5_was_active = fcitx5_state() == 2
	if fcitx5_was_active then
		vim.fn.system({ "fcitx5-remote", "-c" })
	end
end

-- 元々有効だった場合のみオンに戻す
local function resume_fcitx5()
	if fcitx5_was_active and fcitx5_state() == 1 then
		vim.fn.system({ "fcitx5-remote", "-o" })
	end
end

-- Neovimに入った時・フォーカスが戻ってきた時はオフにする
vim.api.nvim_create_autocmd({ "VimEnter", "FocusGained" }, {
	group = group,
	callback = suspend_fcitx5,
})

-- フォーカスが外れた時(別workspaceへ移動など)・Neovimから離れた時は元に戻す
vim.api.nvim_create_autocmd({ "FocusLost", "VimLeave" }, {
	group = group,
	callback = resume_fcitx5,
})
