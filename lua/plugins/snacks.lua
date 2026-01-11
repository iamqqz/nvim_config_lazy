-- lua/plugins/snacks_explorer_keys.lua

return {
	{
		"folke/snacks.nvim",
		-- 添加 Everything Search 集成到 Snacks
		keys = {
			{
				"<leader>F",
				function()
					-- 使用 Snacks 集成 Everything Search
					-- 使用完全自定义的实现，不依赖核心代码中的 es 支持
					-- 通过自定义 finder 实现 Everything Search
					return Snacks.picker.pick({
						title = "Everything Search",
						prompt = "Everything Search: ",
						finder = function(opts, ctx)
							local handle = io.popen('cmd /c "chcp 65001 > nul && es -i "')
							if not handle then
								return function() end
							end
							return function(cb)
								for line in handle:lines() do
									cb({
										text = line,
										file = line,
									})
								end
								handle:close()
							end
						end,
						format = "file",
					})
				end,
				desc = "Find Files (Everything)",
			},
		},
		-- 保留原有的配置选项
		opts = {
			picker = {
				sources = {
					explorer = {
						actions = {
							explorer_sib_f = function(picker, item)
								if not item then
									item = picker:current()
									if not item then
										return
									end
								end

								-- 获取当前条目的父目录路径
								local curr_path = item.file
								local parent_path = vim.fs.dirname(curr_path)

								-- 遍历找到父目录对应的条目，然后找它的第一个子条目
								local found_parent = false
								local first_sibling_idx = nil

								for item_iter, idx in picker:iter() do
									if item_iter == item then
										-- 已经找到当前节点，停止搜索
										break
									elseif found_parent then
										-- 已经找到父节点，现在找它的第一个子条目
										local item_path = item_iter.file
										local item_parent = vim.fs.dirname(item_path)
										if item_parent == parent_path then
											-- 找到第一个子条目
											first_sibling_idx = idx
											break
										end
									else
										-- 寻找父节点
										local item_path = item_iter.file
										if item_path == parent_path and item_iter.dir then
											-- 找到父节点
											found_parent = true
										end
									end
								end

								-- 执行跳转
								if first_sibling_idx then
									-- 使用正确的 API 进行跳转
									picker.list:view(first_sibling_idx)
								end
							end,
							explorer_sib_l = function(picker, item)
								if not item then
									item = picker:current()
									if not item then
										return
									end
								end

								-- 获取当前条目的父目录路径
								local curr_path = item.file
								local parent_path = vim.fs.dirname(curr_path)

								-- 先收集所有条目，以便找到当前节点和兄弟节点
								local all_items = {}
								local curr_idx = nil
								for item_iter, idx in picker:iter() do
									all_items[idx] = item_iter
									if item_iter == item then
										curr_idx = idx
									end
								end

								if not curr_idx then
									return
								end

								-- 从当前节点开始向后遍历，找到最后一个兄弟节点
								local last_sibling_idx = nil
								for i = curr_idx + 1, #all_items do
									local item_iter = all_items[i]
									if not item_iter then
										break
									end

									local item_path = item_iter.file
									local item_parent = vim.fs.dirname(item_path)
									if item_parent == parent_path then
										-- 找到兄弟节点，记录下来
										last_sibling_idx = i
									else
										-- 遇到其他目录，停止搜索
										break
									end
								end

								-- 如果向后没有找到，从当前节点开始向前搜索
								if not last_sibling_idx then
									for i = curr_idx - 1, 1, -1 do
										local item_iter = all_items[i]
										if not item_iter then
											break
										end

										local item_path = item_iter.file
										local item_parent = vim.fs.dirname(item_path)
										if item_parent == parent_path then
											-- 找到兄弟节点，记录下来
											last_sibling_idx = i
										end
									end
								end

								-- 执行跳转
								if last_sibling_idx then
									-- 使用正确的 API 进行跳转
									picker.list:view(last_sibling_idx)
								end
							end,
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
									-- 注意：Everything 的搜索语法中，空格默认表示 AND 逻辑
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
											-- 不需要额外引号，es.exe 会正确处理包含空格的搜索词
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
									-- 注意：Everything 的搜索语法中，空格默认表示 AND 逻辑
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
							-- input = { keys = { ["E"] = "jump_first_sibling", mode = { "n", "i" } } } },
							list = {
								keys = {
									["<S-H>"] = "explorer_sib_f",
									["<S-L>"] = "explorer_sib_l",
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
