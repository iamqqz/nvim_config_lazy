-- lua/plugins/snacks_explorer_keys.lua

-- 公共方法：创建 Everything 搜索选择器
local function create_es_picker(opts)
	opts = opts or {}
	local search_path = opts.search_path or vim.fn.getcwd()
	local search_term = opts.search_term or ""
	local title_prefix = opts.title_prefix or "Everything in"
	local es_arg = opts.es_arg

	-- 处理路径格式，确保在 Windows 系统上正确处理反斜杠
	search_path = string.gsub(search_path, "\\", "/")

	-- 移除路径末尾的斜杠，特别是对于磁盘根目录的情况
	search_path = string.gsub(search_path, "/$", "")

	-- 精简目录名称，如果太长则只显示末尾部分
	local display_path = search_path
	if string.len(search_path) > 50 then
		local parts = vim.split(search_path, "[\\/]")
		if #parts > 3 then
			display_path = "..." .. table.concat(parts, "/", #parts - 2, #parts)
		end
	end

	-- 构建搜索命令，直接使用 cmd 执行，因为用户在 cmd 中测试时能正常工作
	-- 使用 chcp 65001 确保 UTF-8 编码
	local command_ptn = 'cmd /c "chcp 65001 > nul && es %s -path "%s" %s"'
	local command
	command = string.format(command_ptn, opts.es_arg, search_path, search_term)
	command = string.gsub(command, " +$", "")
	-- if search_term ~= "" then
	-- else
	-- 	command = string.format(command_ptn, opts.es_arg, search_path)
	-- end

	-- 保留使用 PowerShell 执行命令的代码，以便在需要时切换
	--[[
	if search_term ~= "" then
		command = string.format(
			'powershell -Command "& {[Console]::OutputEncoding = [System.Text.UTF8Encoding]::UTF8; [Console]::InputEncoding = [System.Text.UTF8Encoding]::UTF8; es -i /a-d -path \"%s\" %s}"',
			search_path, 
			search_term
		)
	else
		command = string.format(
			'powershell -Command "& {[Console]::OutputEncoding = [System.Text.UTF8Encoding]::UTF8; [Console]::InputEncoding = [System.Text.UTF8Encoding]::UTF8; es -i /a-d -path \"%s\"}"',
			search_path
		)
	end
	--]]

	-- 执行命令并获取结果
	local handle = io.popen(command)
	if not handle then
		-- 添加错误提示
		vim.notify("Failed to execute es command: " .. command, vim.log.levels.ERROR)
		return
	end

	local results = {}
	for line in handle:lines() do
		table.insert(results, line)
	end
	handle:close()

	-- 添加调试信息
	if #results == 0 then
		vim.notify("No results found for: " .. search_path, vim.log.levels.INFO)
		vim.notify("Executed command: " .. command, vim.log.levels.INFO)
	else
		vim.notify("Found " .. #results .. " results for: " .. search_path, vim.log.levels.INFO)
	end

	-- 创建 finder 函数
	local function es_finder(opts, ctx)
		return function(cb)
			for _, line in ipairs(results) do
				cb({
					text = line,
					file = line,
				})
			end
		end
	end

	-- 创建并返回选择器
	Snacks.picker.pick({
		title = title_prefix .. " " .. display_path,
		prompt = "(" .. search_term .. "): ",
		finder = es_finder,
		format = "file",
		matcher = {
			-- 与Snacks explorer相同的配置，禁用模糊匹配
			-- fuzzy = false,
			fuzzy = true,
			smartcase = true,
			ignorecase = true,
		},
	})
end

return {
	{
		"folke/snacks.nvim",
		-- 通过自定义命令更好，可以带搜索词
		--[[ 
		keys = {
			{
				"<leader>F",
				function()
					-- 使用 Snacks 集成 Everything Search，在当前工作目录下搜索
					-- 使用完全自定义的实现，不依赖核心代码中的 es 支持
					-- 通过自定义 finder 实现 Everything Search
					local cwd = vim.fn.getcwd()
					-- 精简目录名称，如果太长则只显示末尾部分
					local display_dir = cwd
					if string.len(cwd) > 50 then
						local parts = vim.split(cwd, "[\\/]")
						if #parts > 3 then
							display_dir = "..." .. table.concat(parts, "/", #parts - 2, #parts)
						end
					end
					return Snacks.picker.pick({
						title = "Everything (" .. display_dir .. ")",
						prompt = "Everything (" .. display_dir .. "): ",
						finder = function(opts, ctx)
							-- 获取当前工作目录
							local cwd = vim.fn.getcwd()
							-- 使用PowerShell执行命令，确保UTF-8编码输出
							local handle = io.popen(
								string.format(
									'powershell -Command "[Console]::OutputEncoding = [System.Text.UTF8Encoding]::UTF8; [Console]::InputEncoding = [System.Text.UTF8Encoding]::UTF8; & es -i /a-d -path "%s""',
									cwd
								)
							)
							if not handle then
								return function() end
							end
							return function(cb)
								for line in handle:lines() do
									-- 只返回在当前目录下的文件
									if string.find(line, cwd, 1, true) == 1 then
										cb({
											text = line,
											file = line,
										})
									end
								end
								handle:close()
							end
						end,
						format = "file",
					})
				end,
				desc = "Find Files (Everything in cwd)",
			},
		},
    --]]
		cmd = { "KE" },
		config = function(_, opts)
			-- 创建用户命令 KE
			vim.api.nvim_create_user_command("KE", function(cmd_args)
				create_es_picker({
					search_path = vim.fn.getcwd(),
					search_term = cmd_args.args or "",
					es_arg = "-i -p",
					title_prefix = "Everything",
				})
			end, { desc = "Everything Search in CWD", nargs = "?" })

			-- 应用其他配置
			require("snacks").setup(opts)
		end,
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

								-- 精简目录名称，如果太长则只显示末尾部分
								local display_path = search_path
								if string.len(search_path) > 50 then
									local parts = vim.split(search_path, "[\\/]")
									if #parts > 3 then
										display_path = "..." .. table.concat(parts, "/", #parts - 2, #parts)
									end
								end

								-- 提示用户输入搜索词
								vim.ui.input({
									prompt = "Everything in " .. display_path .. ": ",
								}, function(search_term)
									if not search_term or search_term == "" then
										return
									end

									-- 使用PowerShell执行命令，确保UTF-8编码输出
									local command = string.format(
										'powershell -Command "[Console]::OutputEncoding = [System.Text.UTF8Encoding]::UTF8; [Console]::InputEncoding = [System.Text.UTF8Encoding]::UTF8; & es -i -path "%s" %s"',
										search_path,
										search_term
									)
									local handle = io.popen(command)
									if not handle then
										return
									end

									local results = {}
									for line in handle:lines() do
										table.insert(results, line)
									end
									handle:close()

									-- 创建一个自定义的 Snacks picker 来显示结果
									local function es_finder(opts, ctx)
										return function(cb)
											for _, line in ipairs(results) do
												cb({
													text = vim.fs.basename(line), -- 只显示文件名
													file = line, -- 完整路径用于后续操作
													display_path = display_path, -- 用于显示
												})
											end
										end
									end

									Snacks.picker.pick({
										title = "Everything in " .. display_path .. ": " .. search_term,
										finder = es_finder,
										format = "file",
										-- 添加选择后的动作
										on_select = function(selection, item)
											if item and item.file then
												-- 打开文件
												vim.cmd("edit " .. item.file)
											end
										end,
									})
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

								-- 精简目录名称，如果太长则只显示末尾部分
								local display_path = search_path
								if string.len(search_path) > 50 then
									local parts = vim.split(search_path, "[\\/]")
									if #parts > 3 then
										display_path = "..." .. table.concat(parts, "/", #parts - 2, #parts)
									end
								end

								-- 使用 Snacks 创建一个动态搜索器，直接将输入透传给 ES
								local function live_es_finder(opts, ctx)
									return function(cb)
										-- 每次输入变化时重新执行搜索
										local pattern = ctx.filter.pattern
										if not pattern or pattern == "" then
											-- 如果没有模式，返回空结果
											return
										end

										-- 使用PowerShell执行命令，确保UTF-8编码输出
										local command = string.format(
											'powershell -Command "[Console]::OutputEncoding = [System.Text.UTF8Encoding]::UTF8; [Console]::InputEncoding = [System.Text.UTF8Encoding]::UTF8; & es -i -path "%s" %s"',
											search_path,
											pattern
										)
										local handle = io.popen(command)
										if not handle then
											return
										end

										for line in handle:lines() do
											cb({
												text = vim.fs.basename(line), -- 只显示文件名
												file = line, -- 完整路径用于后续操作
											})
										end
										handle:close()
									end
								end

								Snacks.picker.pick({
									title = "Everything Live in " .. display_path,
									finder = live_es_finder,
									format = "file",
									live = true, -- 启用实时搜索
									-- 添加选择后的动作
									on_select = function(selection, item)
										if item and item.file then
											-- 打开文件
											vim.cmd("edit " .. item.file)
										end
									end,
								})
							end,
							explorer_es_file = function(picker, item)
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

								create_es_picker({
									search_path = search_path,
									search_term = "",
									es_arg = "-i -p /a-d",
									title_prefix = "Everything File",
								})
							end,
							explorer_es_path = function(picker, item)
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

								create_es_picker({
									search_path = search_path,
									search_term = "",
									es_arg = "-i -p /ad",
									title_prefix = "Everything Dir",
								})
							end,
						},
						win = {
							list = {
								keys = {
									["<S-H>"] = "explorer_sib_f",
									["<S-L>"] = "explorer_sib_l",
									-- S-E 无效
									-- ["<S-E>"] = "explorer_es_search",
									-- S-S 无效
									-- ["<S-S>"] = "explorer_es_live_search",
									["<leader>f"] = "explorer_es_file",
									["<leader>p"] = "explorer_es_path",
								},
							},
						},
					},
				},
			},
		},
	},
}
