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
	vim.fn.timer_start(5, function()
		if M.state.last_insert_mode ~= nil then
			ime.set_input_mode(M.state.last_insert_mode, true)
			M.set_cursor_style(M.state.last_insert_mode)
		else
			-- 第一次进入 Insert，记录当前状态
			local current = ime.get_input_mode()
			M.state.last_insert_mode = current
			M.set_cursor_style(current)
		end
	end)
end

-- InsertLeave: 离开 Insert 模式，切换为英文
function M.on_insert_leave()
	M.state.last_insert_mode = ime.get_input_mode()
	-- 强制切换到英文（因为初始状态可能不准确）
	ime.set_input_mode(false, true)
	M.set_cursor_style(false)
end

-- VimEnter: 启动时切换为英文
function M.on_vim_enter()
	M.state.last_insert_mode = ime.get_input_mode()
	vim.fn.timer_start(300, function()
		ime.set_input_mode(false, true)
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

-- Ctrl+Shift+F1: 切换输入法
vim.keymap.set({ "n", "i", "c", "v" }, "<C-S-F1>", function()
	local current = ime.get_input_mode()
	local new_mode = not current
	ime.set_input_mode(new_mode, true)
	M.state.last_insert_mode = new_mode
	M.set_cursor_style(new_mode)
end, { desc = "切换输入法" })

-- Ctrl+Shift+F2: 切换到英文
vim.keymap.set({ "n", "i", "c", "v" }, "<C-S-F2>", function()
	ime.set_input_mode(false, true)
	M.state.last_insert_mode = false
	M.set_cursor_style(false)
end, { desc = "切换到英文" })

-- Ctrl+Shift+F3: 切换到中文
vim.keymap.set({ "n", "i", "c", "v" }, "<C-S-F3>", function()
	ime.set_input_mode(true, true)
	M.state.last_insert_mode = true
	M.set_cursor_style(true)
end, { desc = "切换到中文" })

-- ============================================
-- 导出全局
-- ============================================
_G.windows_ime = M
