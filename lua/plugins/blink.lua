return {
	"saghen/blink.cmp",
	opts = {
		keymap = {
			-- 禁用默认的 C-Space，绑定 Alt + / 为触发键
			["<M-/>"] = { "show", "show_documentation", "hide_documentation" },
			-- 也可以为命令行模式单独设置（如果需要）
			-- ["<M-/>"] = { "show", "fallback" },

			["<CR>"] = { "accept", "fallback" }, -- 智能回车
		},
		accept = {
			behavior = "insert_first_match_if_selected_else_fallback",
			ignore_lsp_preselect = true, -- 忽略 LSP 的“我觉得你想要这个”
		},
	},
}
