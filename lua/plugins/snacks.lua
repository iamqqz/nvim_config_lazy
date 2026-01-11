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
									["<leader>E"] = function(picker)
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
