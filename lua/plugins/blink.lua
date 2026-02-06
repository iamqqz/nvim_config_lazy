return {
	"saghen/blink.cmp",

	-- opts = {
	-- keymap = {
	-- 	-- 禁用默认的 C-Space，绑定 Alt + / 为触发键
	-- 	["<M-/>"] = { "show", "show_documentation", "hide_documentation" },
	-- 	-- 也可以为命令行模式单独设置（如果需要）
	-- 	-- ["<M-/>"] = { "show", "fallback" },
	-- 	["<CR>"] = { "accept", "fallback" }, -- 智能回车
	-- },
	-- },

	opts = {
		completion = {
			list = {
				selection = {
					preselect = false, -- 禁用自动预选第一个建议项
					auto_insert = false,
				},
			},
		},
		-- 如果你使用的是 cmdline 补全，也需要在这里单独设置
		cmdline = {
			completion = {
				list = { selection = { preselect = false } },
			},
		},
	},

	-- opts = {
	-- 	keymap = {
	-- 		preset = "default", -- 或 'enter'
	-- 		["<CR>"] = {}, -- 禁用回车键的补全触发
	-- 		["<C-y>"] = { "select_and_accept" }, -- 建议改用 Ctrl+y 来手动确认补全
	-- 	},
	-- },
}
