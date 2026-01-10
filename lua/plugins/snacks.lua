-- lua/plugins/snacks_explorer_keys.lua

return {
	{
		"folke/snacks.nvim",
		opts = {
			-- 1. 定义新的动作函数 (Action Functions)
			actions = {
				-- 跳转到第一个兄弟节点
				jump_first_sibling2 = function(picker)
					local curr = picker:current()
					if not curr then
						return
					end

					local items = picker:items()
					local curr_idx = picker:current_id()
					local target_idx = curr_idx

					-- 向上查找第一个深度相同且中间没有更浅深度（父级）的节点
					for i = curr_idx - 1, 1, -1 do
						if items[i].tree_depth < curr.tree_depth then
							break -- 遇到了父节点或更高级别，停止
						elseif items[i].tree_depth == curr.tree_depth then
							target_idx = i -- 记录当前深度相同的最早节点
						end
					end
					picker.list:view(target_idx)
				end,

				-- 跳转到最后一个兄弟节点
				jump_last_sibling = function(picker)
					local curr = picker:current()
					if not curr then
						return
					end

					local items = picker:items()
					local curr_idx = picker:current_id()
					local target_idx = curr_idx

					-- 向下查找
					for i = curr_idx + 1, #items do
						if items[i].tree_depth < curr.tree_depth then
							break
						elseif items[i].tree_depth == curr.tree_depth then
							target_idx = i
						end
					end
					picker.list:view(target_idx)
				end,
				-- 定义一个名为 "goto_first_sibling" 的函数
				goto_first_sibling = function(picker)
					local current_item = picker:current()
					if not current_item then
						return
					end

					local first_sibling = nil
					-- 遍历当前资源列表中的所有项目
					for _, item in ipairs(picker:items()) do
						-- 检查父目录和深度是否一致
						if item.dir == current_item.dir and item.depth == current_item.depth then
							first_sibling = item
							break -- 找到第一个就停止
						end
					end

					if first_sibling then
						-- 移动光标到找到的项目
						picker:list():set_current(first_sibling)
					end
				end,

				-- 定义一个名为 "goto_last_sibling" 的函数
				goto_last_sibling = function(picker)
					local current_item = picker:current()
					if not current_item then
						return
					end

					local last_sibling = nil
					-- 遍历所有项目
					for _, item in ipairs(picker:items()) do
						-- 检查父目录和深度是否一致
						if item.dir == current_item.dir and item.depth == current_item.depth then
							last_sibling = item
						end
					end

					if last_sibling then
						picker:list():set_current(last_sibling)
					end
				end,

				first_sibling = function(picker)
					local item = picker:current()
					if not item then
						return
					end

					-- 获取当前条目的父目录路径
					local parent = vim.fn.fnamemodify(item.file, ":h")
					local items = picker:items()

					-- 向上遍历找到第一个父目录相同的条目
					local target_idx = picker:current_id()
					for i = picker:current_id() - 1, 1, -1 do
						if vim.fn.fnamemodify(items[i].file, ":h") == parent then
							target_idx = i
						else
							break -- 已经超出了当前文件夹范围
						end
					end

					picker.list:view(target_idx)
				end,
				jump_first_sibling = function(picker)
					Snacks.notify.info("函数已进入！") -- 如果这句没出，说明键位没对上
					print("in: EE")
					local curr = picker:current()
					if not curr or not curr.tree_depth then
						return
					end

					local items = picker:items()
					local curr_idx = picker:current_id()
					local target_idx = curr_idx

					-- 向上迭代，寻找第一个深度相同的节点
					-- 如果中途遇到深度更浅的（父节点），则停止
					for i = curr_idx - 1, 1, -1 do
						local item = items[i]
						if item.tree_depth < curr.tree_depth then
							break
						elseif item.tree_depth == curr.tree_depth then
							target_idx = i
						end
					end

					-- 使用 view 接口跳转，这是官方推荐的列表滚动 API
					picker.list:view(target_idx)
				end,
			},

			-- 2. 将动作绑定到 Explorer 的键位上
			picker = {
				sources = {
					explorer = {
						win = {
							-- input = { keys = { ["E"] = "jump_first_sibling", mode = { "n", "i" } } },
							list = {
								keys = {
									["<leader>f"] = { "list_top", mode = { "n", "i" } },
									["[S"] = "goto_first_sibling",
									["]S"] = "goto_last_sibling",
									["E"] = function(picker)
										-- 1. 获取当前条目
										local curr = picker:current()
										if not curr then
											return
										end

										-- 2. 直接访问底层 items 数据
										local items = picker:items()
										-- 获取当前光标所在的索引 (使用内部使用的控制索引)
										local curr_idx = picker.list.cursor

										local target_idx = curr_idx
										local target_depth = curr.tree_depth or 0

										-- 3. 向上寻找第一个兄弟节点
										for i = curr_idx - 1, 1, -1 do
											local item = items[i]
											if not item then
												break
											end

											-- 深度比当前小：说明遇到了父节点，停止
											if (item.tree_depth or 0) < target_depth then
												break
											-- 深度相同：更新目标索引
											elseif (item.tree_depth or 0) == target_depth then
												target_idx = i
											end
										end

										-- 4. 执行跳转：使用 picker 的核心 action 方法
										if target_idx ~= curr_idx then
											-- 2026 版官方跳转标准：
											picker.list.cursor = target_idx
											picker:render()
											-- 确保光标在主窗口同步
											vim.api.nvim_win_set_cursor(picker.main, { target_idx, 0 })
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
