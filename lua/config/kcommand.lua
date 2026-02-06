			-- 创建自定义命令
			vim.api.nvim_create_user_command("KOP", function(kop_opts)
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

				-- 检查路径是否存在并且是目录
				if vim.fn.isdirectory(expanded_path) == 1 then
					-- 调用 Snacks API
					Snacks.picker.explorer({
						cwd = expanded_path,
						-- 如果你想让它以浮窗形式打开，可以取消下面注释
						-- layout = "float"
					})
				else
					vim.notify("Error: Not a valid directory: " .. expanded_path, vim.log.levels.ERROR)
				end
			end, {
				nargs = "?", -- 参数变为可选
				complete = "dir", -- 为命令提供目录补全
				desc = "用Snacks打开目录(%:p:h)",
			})

			-- Kcpt: copy filename to clipboard
			vim.api.nvim_create_user_command("Kcpt", function()
				local filename = vim.fn.expand("%:t")
				vim.fn.setreg('+', filename)
				vim.notify("Copied filename: " .. filename, vim.log.levels.INFO)
			end, {
				nargs = 0,
				desc = "Copy current filename to clipboard",
			})

			-- Kcptr: copy filename (root) to clipboard
			vim.api.nvim_create_user_command("Kcptr", function()
				local filename_root = vim.fn.expand("%:t:r")
				vim.fn.setreg('+', filename_root)
				vim.notify("Copied filename (root): " .. filename_root, vim.log.levels.INFO)
			end, {
				nargs = 0,
				desc = "Copy current filename without extension to clipboard",
			})

			-- Kcph: copy path (head) to clipboard
			vim.api.nvim_create_user_command("Kcph", function()
				local path_head = vim.fn.expand("%:h")
				vim.fn.setreg('+', path_head)
				vim.notify("Copied path (head): " .. path_head, vim.log.levels.INFO)
			end, {
				nargs = 0,
				desc = "Copy current file's directory (relative) to clipboard",
			})

			-- Kcpph: copy full path (head) to clipboard
			vim.api.nvim_create_user_command("Kcpph", function()
				local path_full_head = vim.fn.expand("%:p:h")
				vim.fn.setreg('+', path_full_head)
				vim.notify("Copied full path (head): " .. path_full_head, vim.log.levels.INFO)
			end, {
				nargs = 0,
				desc = "Copy current file's full directory path to clipboard",
			})

			-- Kcpp: copy full path to clipboard
			vim.api.nvim_create_user_command("Kcpp", function()
				local path_full = vim.fn.expand("%:p")
				vim.fn.setreg('+', path_full)
				vim.notify("Copied full file path: " .. path_full, vim.log.levels.INFO)
			end, {
				nargs = 0,
				desc = "Copy current file's full path to clipboard",
			})

			-- Kcppr: copy full path (root) to clipboard
			vim.api.nvim_create_user_command("Kcppr", function()
				local path_full_root = vim.fn.expand("%:p:r")
				vim.fn.setreg('+', path_full_root)
				vim.notify("Copied full file path (root): " .. path_full_root, vim.log.levels.INFO)
			end, {
				nargs = 0,
				desc = "Copy current file's full path without extension to clipboard",
			})

			-- Kcppwd: copy current working directory to clipboard
			vim.api.nvim_create_user_command("Kcppwd", function()
				local cwd = vim.fn.getcwd()
				vim.fn.setreg('+', cwd)
				vim.notify("Copied current working directory: " .. cwd, vim.log.levels.INFO)
			end, {
				nargs = 0,
				desc = "Copy current working directory to clipboard",
			})

			-- Kee: open current file's directory in explorer (Windows only)
			if vim.fn.has("win32") == 1 or vim.fn.isdirectory("/mnt/c") == 1 then
				vim.api.nvim_create_user_command("Kee", function()
					local path_to_open = vim.fn.expand("%:p:h")
					if vim.fn.isdirectory(path_to_open) == 1 then
						if vim.fn.has("win32") == 1 then
							vim.fn.system('start "" "' .. path_to_open .. '"')
						else
							-- WSL: use explorer.exe
							vim.fn.system("explorer.exe " .. vim.fn.shellescape(path_to_open))
						end
						vim.notify("Opened: " .. path_to_open, vim.log.levels.INFO)
					else
						vim.notify("Error: Not a valid directory: " .. path_to_open, vim.log.levels.ERROR)
					end
				end, {
					nargs = 0,
					desc = "Open current file's directory in file explorer",
				})

				-- Ket: open current working directory in explorer (Windows only)
				vim.api.nvim_create_user_command("Ket", function()
					local cwd_to_open = vim.fn.getcwd()
					if vim.fn.has("win32") == 1 then
						vim.fn.system('start "" "' .. cwd_to_open .. '"')
					else
						-- WSL: use explorer.exe
						vim.fn.system("explorer.exe " .. vim.fn.shellescape(cwd_to_open))
					end
					vim.notify("Opened: " .. cwd_to_open, vim.log.levels.INFO)
				end, {
					nargs = 0,
					desc = "Open current working directory in file explorer",
				})
			end
