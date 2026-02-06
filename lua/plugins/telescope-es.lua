-- Everything Search integration (Windows only)
return {
	"nvim-telescope/telescope.nvim",
	cond = function()
		-- Only load on Windows (including WSL)
		return vim.fn.has("win32") == 1 or vim.fn.isdirectory("/mnt/c") == 1
	end,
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
