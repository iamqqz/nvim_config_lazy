-- Windows-specific snacks explorer actions (ES search integration)
-- This file is only loaded on Windows (including WSL)

return {
	{
		"folke/snacks.nvim",
		cond = function()
			-- Only load on Windows (including WSL)
			return vim.fn.has("win32") == 1 or vim.fn.isdirectory("/mnt/c") == 1
		end,
		opts = {
			picker = {
				sources = {
					explorer = {
						actions = {
							explorer_es_search = function(picker, item)
								if not item then
									item = picker:current()
									if not item then
										return
									end
								end

								-- 确保当前项是目录
								local search_path = item.file
								if not item.dir then
									-- 如果是文件，使用其父目录
									search_path = vim.fs.dirname(search_path)
								end

								-- 提示用户输入搜索词
								vim.ui.input({
									prompt = "Everything Search in " .. search_path .. ": ",
								}, function(search_term)
									if not search_term or search_term == "" then
										return
									end

									-- 使用 es.exe 进行搜索，设置编码并指定目录
									local telescope = require("telescope")
									local pickers = require("telescope.pickers")
									local finders = require("telescope.finders")
									local conf = require("telescope.config").values

									-- 构建命令参数，确保搜索词被正确传递
									local cmd_args = {
										"cmd",
										"/c",
										string.format(
											'chcp 65001 > nul && es -i -path "%s" %s',
											search_path,
											search_term
										),
									}

									pickers
										.new({}, {
											prompt_title = "Everything Search in "
												.. search_path
												.. ": "
												.. search_term,
											finder = finders.new_oneshot_job(cmd_args, {}),
											sorter = conf.generic_sorter({}),
										})
										:find()
								end)
							end,
							explorer_es_live_search = function(picker, item)
								if not item then
									item = picker:current()
									if not item then
										return
									end
								end

								-- 确保当前项是目录
								local search_path = item.file
								if not item.dir then
									-- 如果是文件，使用其父目录
									search_path = vim.fs.dirname(search_path)
								end

								-- 调起 telescope 搜索框，使用 ES 作为数据源
								local telescope = require("telescope")
								local pickers = require("telescope.pickers")
								local finders = require("telescope.finders")
								local conf = require("telescope.config").values
								local actions = require("telescope.actions")
								local action_state = require("telescope.actions.state")

								-- 创建一个动态的 finder，根据用户输入实时搜索
								local function live_es_finder(prompt)
									if not prompt or prompt == "" then
										return {}
									end

									-- 使用 es.exe 进行实时搜索，设置编码并指定目录
									local command = string.format(
										'cmd /c "chcp 65001 > nul && es -i -path "%s" %s"',
										search_path,
										prompt
									)
									local handle = io.popen(command)
									if not handle then
										return {}
									end

									local results = {}
									for line in handle:lines() do
										table.insert(results, line)
									end
									handle:close()

									return results
								end

								pickers
									.new({}, {
										prompt_title = "Everything Live Search in " .. search_path,
										finder = finders.new_dynamic({
											fn = live_es_finder,
											entry_maker = function(line)
												return {
													value = line,
													display = line,
													ordinal = line,
												}
											end,
										}),
										sorter = conf.generic_sorter({}),
										attach_mappings = function(prompt_bufnr, map)
											actions.select_default:replace(function()
												actions.close(prompt_bufnr)
												local selection = action_state.get_selected_entry()
												if selection then
													vim.cmd("edit " .. selection.value)
												end
											end)
											return true
										end,
									})
									:find()
							end,
							explorer_es_once_search = function(picker, item)
								if not item then
									item = picker:current()
									if not item then
										return
									end
								end

								-- 确保当前项是目录
								local search_path = item.file
								if not item.dir then
									-- 如果是文件，使用其父目录
									search_path = vim.fs.dirname(search_path)
								end

								-- 调起 telescope 搜索框，使用 ES 作为数据源
								local telescope = require("telescope")
								local pickers = require("telescope.pickers")
								local finders = require("telescope.finders")
								local conf = require("telescope.config").values
								local actions = require("telescope.actions")
								local action_state = require("telescope.actions.state")

								-- 只在启动时从 ES 获取一次数据
								local command =
									string.format('cmd /c "chcp 65001 > nul && es -i -path "%s""', search_path)
								local handle = io.popen(command)
								if not handle then
									return
								end

								local results = {}
								for line in handle:lines() do
									table.insert(results, line)
								end
								handle:close()

								-- 使用一次性的 finder，后续由 Telescope 处理过滤
								pickers
									.new({}, {
										prompt_title = "Everything Search in " .. search_path,
										finder = finders.new_table({
											results = results,
											entry_maker = function(line)
												return {
													value = line,
													display = line,
													ordinal = line,
												}
											end,
										}),
										sorter = conf.generic_sorter({}),
										attach_mappings = function(prompt_bufnr, map)
											actions.select_default:replace(function()
												actions.close(prompt_bufnr)
												local selection = action_state.get_selected_entry()
												if selection then
													vim.cmd("edit " .. selection.value)
												end
											end)
											return true
										end,
									})
									:find()
							end,
						},
						win = {
							list = {
								keys = {
									["<S-E>"] = "explorer_es_search",
									["<S-F>"] = "explorer_es_live_search",
									["<S-S>"] = "explorer_es_once_search",
								},
							},
						},
					},
				},
			},
		},
	},
}
