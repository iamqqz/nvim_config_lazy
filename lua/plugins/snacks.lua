-- lua/plugins/snacks_explorer_keys.lua

return {
	{
		"folke/snacks.nvim",
		opts = {
			picker = {
				sources = {
					explorer = {
						win = {
							-- input = { keys = { ["E"] = "jump_first_sibling", mode = { "n", "i" } } },
							list = {
								keys = {
									["<S-H>"] = function(win)
										-- 1. 获取所有活动的 picker 对象
										local Picker = require("snacks.picker.core.picker")
										local pickers = Picker.get()
										local picker = nil
										local list = nil

										-- 2. 遍历找到当前 win 对象对应的 picker 对象
										for _, p in ipairs(pickers) do
											if p.list and p.list.win and p.list.win.win == win.win then
												picker = p
												list = p.list
												break
											end
										end

										if not picker or not list then
											return
										end

										-- 3. 获取当前条目
										local curr = picker:current()
										if not curr then
											return
										end

										-- 4. 获取当前条目的父目录路径
										local curr_path = curr.file
										local parent_path = vim.fs.dirname(curr_path)

										-- 5. 遍历找到父目录对应的条目，然后找它的第一个子条目
										local found_parent = false
										local first_sibling_idx = nil

										for item, idx in picker:iter() do
											if item == curr then
												-- 已经找到当前节点，停止搜索
												break
											elseif found_parent then
												-- 已经找到父节点，现在找它的第一个子条目
												local item_path = item.file
												local item_parent = vim.fs.dirname(item_path)
												if item_parent == parent_path then
													-- 找到第一个子条目
													first_sibling_idx = idx
													break
												end
											else
												-- 寻找父节点
												local item_path = item.file
												if item_path == parent_path and item.dir then
													-- 找到父节点
													found_parent = true
												end
											end
										end

										-- 6. 执行跳转
										if first_sibling_idx then
											-- 使用正确的 API 进行跳转
											list:view(first_sibling_idx)
										end
									end,
									["<S-L>"] = function(win)
										-- 1. 获取所有活动的 picker 对象
										local Picker = require("snacks.picker.core.picker")
										local pickers = Picker.get()
										local picker = nil
										local list = nil

										-- 2. 遍历找到当前 win 对象对应的 picker 对象
										for _, p in ipairs(pickers) do
											if p.list and p.list.win and p.list.win.win == win.win then
												picker = p
												list = p.list
												break
											end
										end

										if not picker or not list then
											return
										end

										-- 3. 获取当前条目
										local curr = picker:current()
										if not curr then
											return
										end

										-- 4. 获取当前条目的父目录路径
										local curr_path = curr.file
										local parent_path = vim.fs.dirname(curr_path)

										-- 5. 先收集所有条目，以便找到当前节点和兄弟节点
										local all_items = {}
										local curr_idx = nil
										for item, idx in picker:iter() do
											all_items[idx] = item
											if item == curr then
												curr_idx = idx
											end
										end

										if not curr_idx then
											return
										end

										-- 6. 从当前节点开始向后遍历，找到最后一个兄弟节点
										local last_sibling_idx = nil
										for i = curr_idx + 1, #all_items do
											local item = all_items[i]
											if not item then
												break
											end

											local item_path = item.file
											local item_parent = vim.fs.dirname(item_path)
											if item_parent == parent_path then
												-- 找到兄弟节点，记录下来
												last_sibling_idx = i
											else
												-- 遇到其他目录，停止搜索
												break
											end
										end

										-- 7. 如果向后没有找到，从当前节点开始向前搜索
										if not last_sibling_idx then
											for i = curr_idx - 1, 1, -1 do
												local item = all_items[i]
												if not item then
													break
												end

												local item_path = item.file
												local item_parent = vim.fs.dirname(item_path)
												if item_parent == parent_path then
													-- 找到兄弟节点，记录下来
													last_sibling_idx = i
												else
													-- 遇到其他目录，停止搜索
													break
												end
											end
										end

										-- 8. 执行跳转
										if last_sibling_idx then
											-- 使用正确的 API 进行跳转
											list:view(last_sibling_idx)
										end
									end,
								},
							},
						},
					},
				},
			},
		},
	},
}
