-- Windows IME 自动切换插件配置
-- 使用 IMM32 API 控制输入法
--
-- 限制：Windows Terminal 使用 TSF 框架，IMM32 只能切换不能准确读取状态
-- 结果：当前为 Toggle 模式

local ime_ok, ime = pcall(require, "utils.windows_ime")
if not ime_ok or not ime.available then
	vim.notify("Windows IME: 模块加载失败", vim.log.levels.WARN)
	return
end

-- ============================================
-- 内部状态
-- ============================================
local M = {
	state = {
		last_insert_mode = nil,  -- 记录 Insert 模式时的输入法状态
		current_mode = "normal",  -- 当前 Neovim 模式
	},
}

-- ============================================
-- 光标颜色指示
-- ============================================
function M.set_cursor_style(is_chinese)
	if is_chinese then
		vim.api.nvim_set_hl(0, "Cursor", { fg = "#ffffff", bg = "#ff5f5f" })
	else
		vim.api.nvim_set_hl(0, "Cursor", { fg = "#ffffff", bg = "#5fafff" })
	end
end

-- ============================================
-- 自动命令处理
-- ============================================

-- InsertEnter: 进入 Insert 模式
function M.on_insert_enter()
	M.state.current_mode = "insert"
	vim.fn.timer_start(5, function()
		-- 恢复上次状态或记录当前状态
		if M.state.last_insert_mode ~= nil then
			ime.set_input_mode(M.state.last_insert_mode)
			M.set_cursor_style(M.state.last_insert_mode)
		else
			local current = ime.get_input_mode()
			M.state.last_insert_mode = current
			M.set_cursor_style(current)
		end
	end)
end

-- InsertLeave: 离开 Insert 模式
function M.on_insert_leave()
	M.state.current_mode = "normal"
	-- 保存当前状态
	M.state.last_insert_mode = ime.get_input_mode()
	-- 切换到英文
	ime.set_input_mode(false)
	M.set_cursor_style(false)
end

-- CmdlineEnter/Leave: 命令行模式
function M.on_cmdline_enter()
	M.state.current_mode = "cmdline"
end

function M.on_cmdline_leave()
	M.state.current_mode = "normal"
	-- 命令行结束后根据当前模式设置输入法
	local nvim_mode = vim.api.nvim_get_mode().mode
	if nvim_mode == "i" then
		if M.state.last_insert_mode ~= nil then
			ime.set_input_mode(M.state.last_insert_mode)
			M.set_cursor_style(M.state.last_insert_mode)
		end
	else
		ime.set_input_mode(false)
		M.set_cursor_style(false)
	end
end

-- VimEnter: Neovim 启动
function M.on_vim_enter()
	M.state.current_mode = "normal"
	M.state.last_insert_mode = false
	vim.fn.timer_start(100, function()
		ime.set_input_mode(false)
		M.set_cursor_style(false)
	end)
end

-- ============================================
-- 用户命令
-- ============================================

function M.toggle()
	local current = ime.get_input_mode()
	local new_mode = not current
	ime.set_input_mode(new_mode)
	M.set_cursor_style(new_mode)
	M.state.last_insert_mode = new_mode
	vim.notify("输入法: " .. (new_mode and "中文" or "英文"), vim.log.levels.INFO)
end

function M.show_status()
	local is_chinese = ime.get_input_mode()
	local mode = vim.api.nvim_get_mode().mode
	local state = M.state.last_insert_mode
	vim.notify(
		string.format("模式: %s | 输入法: %s | 记录: %s",
			mode, is_chinese and "中文" or "英文", state and "中文" or "英文"),
		vim.log.levels.INFO
	)
end

-- ============================================
-- 自动命令注册
-- ============================================
local augroup = vim.api.nvim_create_augroup("WindowsIME", { clear = true })

vim.api.nvim_create_autocmd("InsertEnter", {
	group = augroup,
	callback = function() M.on_insert_enter() end,
	nested = true,
})

vim.api.nvim_create_autocmd("InsertLeave", {
	group = augroup,
	callback = function() M.on_insert_leave() end,
	nested = true,
})

vim.api.nvim_create_autocmd("CmdlineEnter", {
	group = augroup,
	callback = function() M.on_cmdline_enter() end,
})

vim.api.nvim_create_autocmd("CmdlineLeave", {
	group = augroup,
	callback = function() M.on_cmdline_leave() end,
})

vim.api.nvim_create_autocmd("VimEnter", {
	group = augroup,
	callback = function() M.on_vim_enter() end,
	once = true,
})

-- ============================================
-- 命令注册
-- ============================================
vim.api.nvim_create_user_command("IMEToggle", M.toggle, {})
vim.api.nvim_create_user_command("IMEStatus", M.show_status, {})
vim.api.nvim_create_user_command("IMEDebug", function() ime.debug() end, {})
vim.api.nvim_create_user_command("IMEOpenLog", function() ime.open_log() end, {})

-- ============================================
-- 键映射
-- ============================================
-- Ctrl-\ 显示调试信息
vim.keymap.set({ "n", "i", "c", "v" }, "<C-\\>", function()
	local state = ime.get_full_state()
	if state then
		local info = string.format(
			"IME状态: %s | Open=%d Conv=%d(0x%X) | 窗口: %s",
			state.is_chinese and "中文" or "英文",
			state.open_status, state.conversion_mode, state.conversion_mode,
			string.sub(state.hwnd, -8)
		)
		vim.notify(info, vim.log.levels.INFO)
	else
		vim.notify("无法获取 IME 状态", vim.log.levels.WARN)
	end
end, { desc = "显示 IME 调试信息" })

-- ============================================
-- 导出全局
-- ============================================
_G.windows_ime = M

ime.write_log("INFO", "配置加载完成")
