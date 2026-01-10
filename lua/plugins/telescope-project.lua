-- return {
-- 	"nvim-telescope/telescope-project.nvim",
-- 	dependencies = { "nvim-telescope/telescope.nvim" },
-- 	keys = {
-- 		-- 建议映射为 <leader>fp (find project)
-- 		{ "<leader>fp", "<cmd>Telescope project<cr>", desc = "打开收藏的项目/目录" },
-- 	},
-- 	config = function()
-- 		require("telescope").setup({
-- 			extensions = {
-- 				project = {
-- 					base_dirs = {
-- 						-- 你可以设置默认扫描的父目录，也可以不填完全靠手动收藏
-- 						-- "~/projects",
-- 					},
-- 					hidden_files = true, -- 显示隐藏文件
-- 					theme = "dropdown",
-- 					order_by = "recent", -- 按最近使用排序
-- 					-- 关键操作：
-- 					-- 在搜索界面按 <C-a>：添加当前目录到收藏
-- 					-- 在搜索界面按 <C-d>：从列表中删除收藏
-- 					-- 在搜索界面按 <CR>：跳转到该目录并打开文件搜索
-- 				},
-- 			},
-- 		})
-- 		require("telescope").load_extension("project")
-- 	end,
-- }

-- return {
-- 	"nvim-telescope/telescope-project.nvim",
-- 	dependencies = { "nvim-telescope/telescope.nvim" },
-- }

return {
	-- 1. 确保启用 Telescope (如果尚未启用)
	{ import = "lazyvim.plugins.extras.editor.telescope" },

	-- 2. 添加 telescope-project.nvim 插件
	{
		"nvim-telescope/telescope-project.nvim",
		dependencies = { "nvim-telescope/telescope.nvim" },
		-- 将扩展加载进 telescope
		config = function()
			require("telescope").load_extension("project")
		end,
		-- 设置快捷键
		keys = {
			{ "<leader>fs", "<cmd>Telescope project<cr>", desc = "收藏" },
		},
	},
}
