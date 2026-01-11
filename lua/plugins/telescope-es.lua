--
return {
	"nvim-telescope/telescope.nvim",
	keys = {
		{
			"<leader>fv",
			function()
				require("telescope.builtin").find_files({
					prompt_title = "Everything Search",
					-- 核心配置：直接调用 es.exe 执行搜索
					-- -r 表示使用正则表达式，-p 表示路径匹配
					find_command = { "cmd", "/c", "chcp 65001 > nul && es", "-i", "-p" },
					-- find_command = { "es", "-r", "-p" },
				})
			end,
			desc = "Find Files (Everything)",
		},
	},
}
