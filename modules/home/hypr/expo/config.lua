hl.config({
	plugin = {
		hyprexpo = {
			skip_empty = true,
			label_enable = true,
			label_text_mode = "id",
		},
	},
})
hl.bind("SUPER + TAB", function()
	hl.plugin.hyprexpo.expo("toggle")
end)
hl.define_submap("hyprexpo", function()
	-- expo 表示中は submap が hyprexpo に切り替わるので、閉じる用にここでも bind する
	hl.bind("SUPER + TAB", function()
		hl.plugin.hyprexpo.expo("toggle")
	end)
	hl.bind("h", function()
		hl.plugin.hyprexpo.kb_focus("left")
	end)
	hl.bind("l", function()
		hl.plugin.hyprexpo.kb_focus("right")
	end)
	hl.bind("k", function()
		hl.plugin.hyprexpo.kb_focus("up")
	end)
	hl.bind("j", function()
		hl.plugin.hyprexpo.kb_focus("down")
	end)
	hl.bind("return", function()
		hl.plugin.hyprexpo.kb_confirm()
	end)
	hl.bind("escape", function()
		hl.plugin.hyprexpo.expo("cancel")
	end)
end)
