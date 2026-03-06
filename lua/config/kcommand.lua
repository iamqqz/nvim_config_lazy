-- Nfo: 切换 explorer（未打开则打开，已打开则关闭）
vim.api.nvim_create_user_command("Nfo", function(kop_opts)
	local path_arg = kop_opts.fargs[1]
	local target_path

	if not path_arg or path_arg == "" then
		target_path = vim.fn.expand("%:p:h")
	else
		target_path = path_arg
	end

	local expanded_path = vim.fn.expand(target_path)

	if vim.fn.isdirectory(expanded_path) == 1 then
		Snacks.picker.explorer({
			cwd = expanded_path,
		})
	else
		vim.notify("Error: Not a valid directory: " .. expanded_path, vim.log.levels.ERROR)
	end
end, {
	nargs = "?",
	complete = "dir",
	desc = "Toggle Snacks explorer",
})

-- Nf: 只打开 explorer，不关闭（如果已打开则什么都不做）
vim.api.nvim_create_user_command("Nf", function(kop_opts)
	local path_arg = kop_opts.fargs[1]
	local target_path

	if not path_arg or path_arg == "" then
		-- 如果没有提供参数，获取当前文件所在目录
		target_path = vim.fn.expand("%:p:h")
	else
		-- 如果提供了参数，使用该参数
		target_path = path_arg
	end

	-- 展开路径中的 ~, $HOME 等变量
	local expanded_path = vim.fn.expand(target_path)

	-- 检查是否已有 explorer 打开
	local existing = Snacks.picker.get({ source = "explorer" })[1]
	if existing then
		-- 已打开，不做任何操作
		return
	end

	-- 检查路径是否存在并且是目录
	if vim.fn.isdirectory(expanded_path) == 1 then
		-- 调用 Snacks API
		Snacks.picker.explorer({
			cwd = expanded_path,
		})
	else
		vim.notify("Error: Not a valid directory: " .. expanded_path, vim.log.levels.ERROR)
	end
end, {
	nargs = "?", -- 参数变为可选
	complete = "dir", -- 为命令提供目录补全
	desc = "用Snacks打开目录(%:p:h)，已打开时不关闭",
})

-- Kcpt: copy filename to clipboard
vim.api.nvim_create_user_command("Kcpt", function()
	local filename = vim.fn.expand("%:t")
	vim.fn.setreg("+", filename)
	vim.notify("Copied filename: " .. filename, vim.log.levels.INFO)
end, {
	nargs = 0,
	desc = "Copy current filename to clipboard",
})

-- Kcptr: copy filename (root) to clipboard
vim.api.nvim_create_user_command("Kcptr", function()
	local filename_root = vim.fn.expand("%:t:r")
	vim.fn.setreg("+", filename_root)
	vim.notify("Copied filename (root): " .. filename_root, vim.log.levels.INFO)
end, {
	nargs = 0,
	desc = "Copy current filename without extension to clipboard",
})

-- Kcph: copy path (head) to clipboard
vim.api.nvim_create_user_command("Kcph", function()
	local path_head = vim.fn.expand("%:h")
	vim.fn.setreg("+", path_head)
	vim.notify("Copied path (head): " .. path_head, vim.log.levels.INFO)
end, {
	nargs = 0,
	desc = "Copy current file's directory (relative) to clipboard",
})

-- Kcpph: copy full path (head) to clipboard
vim.api.nvim_create_user_command("Kcpph", function()
	local path_full_head = vim.fn.expand("%:p:h")
	vim.fn.setreg("+", path_full_head)
	vim.notify("Copied full path (head): " .. path_full_head, vim.log.levels.INFO)
end, {
	nargs = 0,
	desc = "Copy current file's full directory path to clipboard",
})

-- Kcpp: copy full path to clipboard
vim.api.nvim_create_user_command("Kcpp", function()
	local path_full = vim.fn.expand("%:p")
	vim.fn.setreg("+", path_full)
	vim.notify("Copied full file path: " .. path_full, vim.log.levels.INFO)
end, {
	nargs = 0,
	desc = "Copy current file's full path to clipboard",
})

-- Kcppr: copy full path (root) to clipboard
vim.api.nvim_create_user_command("Kcppr", function()
	local path_full_root = vim.fn.expand("%:p:r")
	vim.fn.setreg("+", path_full_root)
	vim.notify("Copied full file path (root): " .. path_full_root, vim.log.levels.INFO)
end, {
	nargs = 0,
	desc = "Copy current file's full path without extension to clipboard",
})

-- Kcppwd: copy current working directory to clipboard
vim.api.nvim_create_user_command("Kcppwd", function()
	local cwd = vim.fn.getcwd()
	vim.fn.setreg("+", cwd)
	vim.notify("Copied current working directory: " .. cwd, vim.log.levels.INFO)
end, {
	nargs = 0,
	desc = "Copy current working directory to clipboard",
})

-- Kee: open current file's directory in explorer (并选中当前文件)
vim.api.nvim_create_user_command("Kee", function()
	local filepath = vim.fn.expand("%:p")
	if filepath and filepath ~= "" then
		-- 将路径转换为 Windows 格式（反斜杠）
		local winpath = filepath:gsub("/", "\\")
		-- 使用 explorer.exe 的 /select 参数选中文件
		local handle, pid = vim.loop.spawn("explorer.exe", {
			args = { "/select," .. winpath },
			detach = true,
		})
		if not handle then
			vim.notify("Failed to open explorer", vim.log.levels.ERROR)
		else
			vim.notify("Opened: " .. filepath, vim.log.levels.INFO)
		end
	else
		vim.notify("Error: No file loaded", vim.log.levels.ERROR)
	end
end, {
	nargs = 0,
	desc = "Open current file's directory in Windows Explorer (with file selected)",
})

-- Ket: open current working directory in explorer
vim.api.nvim_create_user_command("Ket", function()
	local cwd_to_open = vim.fn.getcwd()
	local winpath = cwd_to_open:gsub("/", "\\")
	local handle, pid = vim.loop.spawn("explorer.exe", {
		args = { winpath },
		detach = true,
	})
	if not handle then
		vim.notify("Failed to open explorer", vim.log.levels.ERROR)
	else
		vim.notify("Opened: " .. cwd_to_open, vim.log.levels.INFO)
	end
end, {
	nargs = 0,
	desc = "Open current working directory in Windows Explorer",
})
