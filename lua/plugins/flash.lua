return {
	-- 1. 确保 flash.nvim 已安装 (LazyVim 默认自带)
	{
		"folke/flash.nvim",
		opts = {
			-- 你的基础配置
		},
	},

	-- 2. 添加拼音支持插件 (推荐这个)
	{
		"folke/flash.nvim",
		dependencies = {
			{
				"rainzm/flash-zh.nvim",
				config = function()
					-- 配置快捷键，比如用 <leader>z 触发拼音搜索
					vim.keymap.set("n", "<leader>z", function()
						require("flash-zh").jump({
							-- 这里可以使用拼音首字母匹配
						})
					end, { desc = "Flash Pinyin" })
				end,
			},
		},
	},
}
