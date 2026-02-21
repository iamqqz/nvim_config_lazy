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

	-- 注意：这只能检测系统默认代码页（由 Beta 设置决定）
	-- 无法检测启动 nvim 前通过 chcp 设置的代码页
	local ffi = require("ffi")
	ffi.cdef([[int GetConsoleOutputCP(void);]])
	local cp = ffi.C.GetConsoleOutputCP()
	local need_convert = (cp == 936)

	-- 构建搜索命令
	local command_ptn = "es %s -path %s %s"
	local command
	command = string.format(command_ptn, opts.es_arg, search_path, search_term)
	command = string.gsub(command, " +$", "")

	-- 执行命令并获取结果
	local handle = io.popen(command .. " 2>&1")
	if not handle then
		vim.notify("Failed to execute es command", vim.log.levels.ERROR)
		return
	end

	-- vim.notify("cmd: " .. command, vim.log.levels.INFO)

	-- 读取全部输出
	local raw = handle:read("*a")
	handle:close()

	local results = {}

	local content = raw
	if need_convert then
		local converted = vim.iconv(raw, "gbk", "utf-8")
		if converted then
			content = converted
		end
	end

	-- 按行分割
	for line in content:gmatch("[^\r\n]+") do
		if line ~= "" then
			table.insert(results, line)
		end
	end

	-- 添加调试信息
	-- vim.notify("Command: " .. command .. ", result count: " .. #results, vim.log.levels.INFO)
	if #results == 0 then
		vim.notify("No results found for: " .. search_path, vim.log.levels.INFO)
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
		format = opts.format or "file",
		on_select = opts.on_select,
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
		config = function(_, opts)
			-- 覆盖 print_path 动作：同时打印和复制路径到剪贴板
			opts = opts or {}
			opts.picker = opts.picker or {}
			opts.picker.actions = opts.picker.actions or {}

			local Snacks = require("snacks")
			local picker_util = require("snacks.picker.util")

			-- 自定义 print_path 动作
			opts.picker.actions.print_path = function(picker, item)
				local path = item and picker_util.path(item) or picker:dir()
				local full_path = vim.fn.fnamemodify(path, ":p")
				-- 打印路径
				-- print(full_path)
				-- 同时复制到剪贴板
				vim.fn.setreg("+", full_path)
				vim.notify("Copied: " .. full_path, vim.log.levels.INFO)
			end

			-- Kef: Everything anything in CWD CWD下通过es查找文件 (搜索词可选)
			-- 创建用户命令 Kff full path find file
			vim.api.nvim_create_user_command("Kfa", function(cmd_args)
				create_es_picker({
					search_path = vim.fn.getcwd(),
					search_term = cmd_args.args or "",
					es_arg = "-p ",
					format = "text",
					title_prefix = "Everything anything",
				})
			end, { desc = "Everything anything in CWD", nargs = "?" })

			-- Kf: Everything Search in CWD CWD下通过es查找文件 (搜索词可选)
			-- 创建用户命令 Kff full path find file
			vim.api.nvim_create_user_command("Kff", function(cmd_args)
				create_es_picker({
					search_path = vim.fn.getcwd(),
					search_term = cmd_args.args or "",
					es_arg = "-p /a-d",
					title_prefix = "Everything fullpath",
				})
			end, { desc = "Everything Fullpath File in CWD", nargs = "?" })

			-- 创建用户命令 Kfn   find file name
			vim.api.nvim_create_user_command("Kfn", function(cmd_args)
				create_es_picker({
					search_path = vim.fn.getcwd(),
					search_term = cmd_args.args or "",
					es_arg = "/a-d",
					title_prefix = "Everything file name",
				})
			end, { desc = "Everything File in CWD", nargs = "?" })

			-- 创建用户命令 Nes: 在当前工作目录下es搜索，然后选择一个目录打开
			vim.api.nvim_create_user_command("Nes", function(cmd_args)
				create_es_picker({
					search_path = vim.fn.getcwd(),
					search_term = cmd_args.args or "",
					es_arg = "/ad",
					title_prefix = "Select Directory to Open",
					format = "text",
					on_select = function(selection, item)
						if item and item.file then
							local selected_path = item.file
							-- 直接使用 es 返回的路径，因为已经是完整路径且已过滤为目录
							Snacks.picker.explorer({
								cwd = selected_path,
							})
						end
					end,
				})
			end, { desc = "Search and select directory to open", nargs = "?" })

			-- 创建用户命令 Ktn: 指定后缀名进行搜索，可选第二个参数为搜索词
			vim.api.nvim_create_user_command("Ktn", function(cmd_args)
				local args = vim.split(cmd_args.args or "", " ")
				local ext = args[1]

				if not ext or ext == "" then
					vim.notify("Usage: :Ktn <extension> [search_term]", vim.log.levels.WARN)
					return
				end

				local term = ""
				if #args > 1 then
					term = table.concat(args, " ", 2)
				end

				create_es_picker({
					search_path = vim.fn.getcwd(),
					search_term = term,
					es_arg = "/a-d ext:" .. ext,
					title_prefix = "Ext: " .. ext,
					format = "file",
				})
			end, { desc = "Search files by extension in CWD (e.g., :Kext lua search_term)", nargs = "+" })

			-- 应用其他配置
			require("snacks").setup(opts)
		end,
		opts = {
			picker = {
				ignored = true, -- git ignored
				hidden = true, -- 通常也建议开启显示隐藏文件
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
								-- 即使遇到展开的目录，也要继续遍历，直到找到真正的兄弟节点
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
									["<Esc>"] = false, -- 禁用 Esc 关闭 explorer，只保留 q 关闭
									["<c-j>"] = false, -- 禁用 Esc 关闭 explorer，只保留 q 关闭
									["<c-k>"] = false, -- 禁用 Esc 关闭 explorer，只保留 q 关闭
									["/"] = false, -- 禁用 toggle_focus，使用原生 / 搜索
									-- ["<leader>f"] = "explorer_es_file",
									-- ["<leader>p"] = "explorer_es_path",
								},
							},
						},
					},
				},
			},
		},
	},
}
