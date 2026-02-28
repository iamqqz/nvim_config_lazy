-- Windows IME 自动切换插件配置
-- 使用 IMM32 API 控制输入法
--
-- 功能：
-- - 启动时切换为英文
-- - Normal 模式：英文
-- - Insert 模式：恢复之前的状态

local ime_ok, ime = pcall(require, "utils.windows_ime")
if not ime_ok or not ime.available then
	vim.notify("Windows IME: 模块加载失败", vim.log.levels.WARN)
	return
end

-- ============================================
-- 内部状态
-- ============================================
vim.notify("Init 最后状态", vim.log.levels.INFO)
local M = {
	state = {
		last_insert_mode = nil, -- 记录 Insert 模式时的输入法状态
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

-- InsertEnter: 进入 Insert 模式，恢复之前的状态
function M.on_insert_enter()
	local mode_str = M.state.last_insert_mode == nil and "nil" or (M.state.last_insert_mode and "中" or "英")
	-- vim.notify("i-最后状态:" .. mode_str, vim.log.levels.INFO)
	vim.fn.timer_start(5, function()
		if M.state.last_insert_mode ~= nil then
			-- vim.notify("i-恢复状态:" .. (M.state.last_insert_mode and "中" or "英"), vim.log.levels.INFO)
			ime.set_input_mode(M.state.last_insert_mode)
			local current = ime.get_input_mode()
			-- vim.notify("i-恢复成为:" .. (current and "中" or "英"), vim.log.levels.INFO)
			M.set_cursor_style(M.state.last_insert_mode)
		else
			-- 第一次进入 Insert，记录当前状态
			local current = ime.get_input_mode()
			M.state.last_insert_mode = current
			-- vim.notify("i-初始设置:" .. (current and "中" or "英"), vim.log.levels.INFO)
			M.set_cursor_style(current)
		end
	end)
end

-- InsertLeave: 离开 Insert 模式，切换为英文
function M.on_insert_leave()
	M.state.last_insert_mode = ime.get_input_mode()
	-- vim.notify("n-记住状态:" .. (M.state.last_insert_mode and "中" or "英"), vim.log.levels.INFO)
	-- 强制切换到英文（因为初始状态可能不准确）
	ime.set_input_mode(false, true, "InsertLeave")
	local n_mode = ime.get_input_mode()
	-- vim.notify("n-切换英文:" .. (n_mode and "中" or "英"), vim.log.levels.INFO)
	M.set_cursor_style(false)
end

-- VimEnter: 启动时切换为英文
function M.on_vim_enter()
	local g_mode = ime.get_input_mode()
	-- vim.notify("g-进入状态:" .. (g_mode and "中" or "英"), vim.log.levels.INFO)
	M.state.last_insert_mode = g_mode
	vim.fn.timer_start(100, function()
		ime.set_input_mode(false, true, "VimEnter")
		local n_mode = ime.get_input_mode()
		-- vim.notify("g-设置状态:" .. (n_mode and "中" or "英"), vim.log.levels.INFO)
		M.set_cursor_style(false)
	end)
end

-- ============================================
-- 自动命令注册
-- ============================================
local augroup = vim.api.nvim_create_augroup("WindowsIME", { clear = true })

vim.api.nvim_create_autocmd("InsertEnter", {
	group = augroup,
	callback = function()
		M.on_insert_enter()
	end,
	nested = true,
})

vim.api.nvim_create_autocmd("InsertLeave", {
	group = augroup,
	callback = function()
		M.on_insert_leave()
	end,
	nested = true,
})

vim.api.nvim_create_autocmd("VimEnter", {
	group = augroup,
	callback = function()
		M.on_vim_enter()
	end,
	once = true,
})

-- ============================================
-- 键映射
-- ============================================

-- Ctrl-\ 显示调试信息
-- vim.keymap.set({ "n", "i", "c", "v" }, "<C-\\>", function()
-- 	local state = ime.get_full_state()
-- 	if state then
-- 		local info = string.format(
-- 			"IME: %s | Open=%d Conv=0x%X | 记录: %s",
-- 			state.is_chinese and "中" or "英",
-- 			state.open_status,
-- 			state.conversion_mode,
-- 			M.state.last_insert_mode and "中" or "英"
-- 		)
-- 		vim.notify(info, vim.log.levels.INFO)
-- 	else
-- 		vim.notify("无法获取 IME 状态", vim.log.levels.WARN)
-- 	end
-- end, { desc = "显示 IME 状态" })

-- Ctrl+Shift+F1: 切换输入法
vim.keymap.set({ "n", "i", "c", "v" }, "<C-S-F1>", function()
	local current = ime.get_input_mode()
	local new_mode = not current
	ime.set_input_mode(new_mode, true, "F1_toggle")
	M.state.last_insert_mode = new_mode
	M.set_cursor_style(new_mode)
	-- vim.notify("IME: " .. (new_mode and "中文" or "英文"), vim.log.levels.INFO)
end, { desc = "切换输入法" })

-- Ctrl+Shift+F2: 切换到英文
vim.keymap.set({ "n", "i", "c", "v" }, "<C-S-F2>", function()
	ime.set_input_mode(false, true, "F2_english")
	M.state.last_insert_mode = false
	M.set_cursor_style(false)
	-- vim.notify("IME: 英文", vim.log.levels.INFO)
end, { desc = "切换到英文" })

-- Ctrl+Shift+F3: 切换到中文
vim.keymap.set({ "n", "i", "c", "v" }, "<C-S-F3>", function()
	ime.set_input_mode(true, true, "F3_chinese")
	M.state.last_insert_mode = true
	M.set_cursor_style(true)
	-- vim.notify("IME: 中文", vim.log.levels.INFO)
end, { desc = "切换到中文" })

-- ============================================
-- 导出全局
-- ============================================
_G.windows_ime = M

ime.write_log("INFO", "配置加载完成")
