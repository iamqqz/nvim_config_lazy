return {
	"saghen/blink.cmp",

	opts = {
		keymap = {
			-- 正常模式下使用 Alt + / 触发补全
			["<M-/>"] = { "show", "show_documentation", "hide_documentation" },
			-- 命令行模式下使用 Ctrl + / 触发补全
			["<C-/>"] = { "show", "fallback" },
			-- 回车键用于接受补全
			["<CR>"] = { "accept", "fallback" },
		},
		completion = {
			list = {
				selection = {
					preselect = false, -- 禁用自动预选第一个建议项
					auto_insert = false,
				},
			},
		},
		-- 命令行补全配置
		cmdline = {
			completion = {
				list = { selection = { preselect = false } },
			},
		},

		sources = {
			-- 路径提供者配置
			providers = {
				path = {
					opts = {
						-- 允许显示隐藏文件
						show_hidden_files_by_default = true,
					},
				},
			},
		},
	},
}
