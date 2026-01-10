-- return {
-- 	"nvim-telescope/telescope.nvim",
-- 	keys = {
-- 		{
-- 			"<leader>fE",
-- 			function()
-- 				require("telescope.builtin").find_files({
-- 					prompt_title = "Everything 全盘秒搜 (UTF-8)",
-- 					-- 关键参数：-u 表示强制 UTF-8 输出
-- 					-- -i 忽略大小写, -p 模糊匹配, -n 100 限制数量
-- 					find_command = { "es", "-u", "-i", "-p", "-n", "100" },
-- 					entry_maker = require("telescope.make_entry").gen_from_file({}),
-- 					previewer = false,
-- 				})
-- 			end,
-- 			desc = "Everything 搜索",
-- 		},
-- 	},
-- }

-- return {
-- 	"nvim-telescope/telescope.nvim",
-- 	keys = {
-- 		{
-- 			"<leader>fE",
-- 			function()
-- 				require("telescope.builtin").find_files({
-- 					prompt_title = "Everything 全盘秒搜",
-- 					-- es 参数：-i 忽略大小写, -p 模糊匹配, -n 100 限制结果数防止内存溢出
-- 					find_command = { "es", "-i", "-p", "-n", "100" },
-- 					-- 核心：必须处理 entry 才能正确打开文件
-- 					entry_maker = require("telescope.make_entry").gen_from_file({}),
-- 					previewer = false, -- 全盘搜索建议关闭预览，速度极快
-- 				})
-- 			end,
-- 			desc = "Everything 搜索 (全盘)",
-- 		},
-- 	},
-- }

-- -- lua/plugins/everything.lua
-- return {
--   "nvim-telescope/telescope.nvim",
--   keys = {
--     {
--       "<leader>fE",
--       function()
--         require("telescope.builtin").find_files({
--           prompt_title = "Everything 搜索",
--           -- 严格按照数组拆分参数，不要合并！
--           find_command = { "es", "-u", "-i", "-p", "-n", "100" },
--           entry_maker = require("telescope.make_entry").gen_from_file({}),
--           previewer = false,
--         })
--       end,
--       desc = "Everything 搜索",
--     },
--   },
-- }
--
return {
	"nvim-telescope/telescope.nvim",
	keys = {
		-- 绑定快捷键：<leader>fe (Find Everything)
		{
			"<leader>fv",
			function()
				require("telescope.builtin").find_files({
					prompt_title = "Everything Search",
					-- 核心配置：直接调用 es.exe 执行搜索
					-- -r 表示使用正则表达式，-p 表示路径匹配
					find_command = { "cmd", "/c", "chcp 65001 > nul && es", "-r", "-p" },
					-- find_command = { "es", "-r", "-p" },
				})
			end,
			desc = "Find Files (Everything)",
		},
	},
}
