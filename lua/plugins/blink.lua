return {
	"saghen/blink.cmp",
	opts = {
		keymap = {
			-- 禁用默认的 C-Space，绑定 Alt + / 为触发键
			["<M-/>"] = { "show", "show_documentation", "hide_documentation" },
			-- 也可以为命令行模式单独设置（如果需要）
			-- ["<M-/>"] = { "show", "fallback" },
		},
	},
}
