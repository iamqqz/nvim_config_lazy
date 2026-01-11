-- lua/plugins/snacks_explorer_keys.lua

return {
	{
		"folke/snacks.nvim",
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
						},
						win = {
							-- input = { keys = { ["E"] = "jump_first_sibling", mode = { "n", "i" } } } },
							list = {
								keys = {
									["<S-H>"] = "explorer_sib_f",
									["<S-L>"] = "explorer_sib_l",
								},
							},
						},
					},
				},
			},
		},
	},
}
