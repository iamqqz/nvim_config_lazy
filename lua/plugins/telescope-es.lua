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
					find_command = { "cmd", "/c", "chcp 65001 > nul && es", "-i", "-p" },
				})
			end,
			desc = "Find Files (Everything)",
		},
	},
}
