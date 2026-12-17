-- skkeleton 本体の設定(初期化直前に一度だけ呼ばれる)
vim.api.nvim_create_autocmd("User", {
	pattern = "skkeleton-initialize-pre",
	callback = function()
		vim.fn["skkeleton#config"]({
			-- { { 辞書のパス, エンコーディング }, ... } の形式で渡す
			globalDictionaries = { { vim.g.skk_dict_path, "euc-jp" } },
			eggLikeNewline = true,
		})
	end,
})

-- ddc: skkeleton の変換候補を表示する
vim.fn["ddc#custom#patch_global"]({
	ui = "native",
	sources = { "skkeleton" },
	sourceOptions = {
		skkeleton = {
			mark = "skk",
			matchers = {},
			sorters = {},
			converters = {},
			isVolatile = true,
			minAutoCompleteLength = 1,
		},
	},
})

-- ddc は skkeleton が初期化された後に一度だけ有効化する
vim.api.nvim_create_autocmd("User", {
	pattern = "skkeleton-initialize-post",
	once = true,
	callback = function()
		vim.fn["ddc#enable"]()
	end,
})
