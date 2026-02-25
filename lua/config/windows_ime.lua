-- Windows IME 自动切换插件
-- 使用 FFI 直接调用 Windows API，无需外部依赖

local ime_ok, ime = pcall(require, "utils.windows_ime")

if not ime_ok or not ime.available then
  vim.notify("Windows IME: 模块加载失败", vim.log.levels.WARN)
  return
end

local M = {
  state = {
    last_insert_mode = nil,  -- 记录 Insert 模式时的输入法状态
    current_mode = "normal",   -- 当前 Neovim 模式
  },
}

-- ============================================
-- 光标控制
-- ============================================

-- 设置光标颜色
-- @param is_chinese boolean true=中文(红色), false=英文(蓝色)
function M.set_cursor_style(is_chinese)
  if is_chinese then
    -- 中文：红色光标
    vim.api.nvim_set_hl(0, "Cursor", { fg = "#ffffff", bg = "#ff5f5f" })
  else
    -- 英文：蓝色光标
    vim.api.nvim_set_hl(0, "Cursor", { fg = "#ffffff", bg = "#5fafff" })
  end
end

-- 光标颜色 toggle（测试用）
function M.toggle_cursor()
  M.cursor_is_red = not M.cursor_is_red
  M.set_cursor_style(M.cursor_is_red)
  vim.notify("光标: " .. (M.cursor_is_red and "红色" or "蓝色"), vim.log.levels.INFO)
end

-- ============================================
-- 自动命令处理
-- ============================================

-- InsertEnter: 进入 Insert 模式时触发
-- 逻辑：恢复上次 Insert 模式时的输入法状态
function M.on_insert_enter()
  M.state.current_mode = "insert"

  -- 延迟执行，等待状态稳定
  vim.fn.timer_start(5, function()
    if M.state.last_insert_mode ~= nil then
      -- 有记录的状态，恢复它
      ime.set_input_mode(M.state.last_insert_mode)
    else
      -- 第一次进入，记录当前状态
      M.state.last_insert_mode = ime.get_input_mode()
    end
    M.set_cursor_style(M.state.last_insert_mode)
  end)
end

-- InsertLeave: 离开 Insert 模式时触发（Esc, Ctrl-c 等）
-- 逻辑：切换到英文，并记住当前状态以便下次恢复
function M.on_insert_leave()
  M.state.current_mode = "normal"

  -- 读取当前输入法状态并保存
  M.state.last_insert_mode = ime.get_input_mode()

  -- 切换到英文
  ime.set_input_mode(false)
  M.set_cursor_style(false)
end

-- CmdlineEnter: 进入命令行模式时触发
-- 逻辑：不切换输入法（避免干扰）
function M.on_cmdline_enter()
  M.state.current_mode = "cmdline"
  -- 不做任何事
end

-- CmdlineLeave: 离开命令行模式时触发
function M.on_cmdline_leave()
  M.state.current_mode = "normal"

  -- 如果当前是 Insert 模式，恢复之前的输入法状态
  if vim.api.nvim_get_mode().mode == "i" then
    if M.state.last_insert_mode ~= nil then
      ime.set_input_mode(M.state.last_insert_mode)
      M.set_cursor_style(M.state.last_insert_mode)
    end
  else
    -- Normal 模式，确保是英文
    ime.set_input_mode(false)
    M.set_cursor_style(false)
  end
end

-- VimEnter: Neovim 启动完成后触发
-- 逻辑：初始化状态
function M.on_vim_enter()
  M.state.current_mode = "normal"
  M.state.last_insert_mode = false  -- 默认英文
  ime.set_input_mode(false)
  M.set_cursor_style(false)
end

-- ============================================
-- 用户命令
-- ============================================

-- IMEToggle: 手动切换输入法
function M.toggle()
  local current = ime.get_input_mode()
  local new_mode = not current

  ime.set_input_mode(new_mode)
  M.set_cursor_style(new_mode)
  M.state.last_insert_mode = new_mode

  vim.notify("输入法: " .. (new_mode and "中文" or "英文"), vim.log.levels.INFO)
end

-- IMEStatus: 显示当前状态
function M.show_status()
  local is_chinese = ime.get_input_mode()
  local mode = vim.api.nvim_get_mode().mode
  vim.notify(string.format("模式: %s | 输入法: %s", mode, is_chinese and "中文" or "英文"), vim.log.levels.INFO)
end

-- IMETest: 运行测试
function M.run_test()
  ime.test()
end

-- ============================================
-- 自动命令注册
-- ============================================

local augroup = vim.api.nvim_create_augroup("WindowsIME", { clear = true })

-- 进入 Insert 模式
vim.api.nvim_create_autocmd("InsertEnter", {
  group = augroup,
  callback = function() M.on_insert_enter() end,
  nested = true,  -- 允许嵌套调用
})

-- 离开 Insert 模式
vim.api.nvim_create_autocmd("InsertLeave", {
  group = augroup,
  callback = function() M.on_insert_leave() end,
  nested = true,
})

-- 进入命令行模式
vim.api.nvim_create_autocmd("CmdlineEnter", {
  group = augroup,
  callback = function() M.on_cmdline_enter() end,
})

-- 离开命令行模式
vim.api.nvim_create_autocmd("CmdlineLeave", {
  group = augroup,
  callback = function() M.on_cmdline_leave() end,
})

-- Neovim 启动完成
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
vim.api.nvim_create_user_command("IMETest", M.run_test, {})
vim.api.nvim_create_user_command("IMEDebug", function() ime.debug() end, {})
vim.api.nvim_create_user_command("IMECursorRed", function() M.set_cursor_style(true) vim.notify("光标: 红色") end, {})
vim.api.nvim_create_user_command("IMECursorBlue", function() M.set_cursor_style(false) vim.notify("光标: 蓝色") end, {})
vim.api.nvim_create_user_command("IMECursorToggle", function() M.toggle_cursor() end, {})

-- ============================================
-- 键映射
-- ============================================

-- Ctrl+\ 切换输入法
vim.keymap.set({ "n", "i", "c", "v" }, "<C-\\>", function()
  ime.toggle_input_mode()
  local is_chinese = ime.get_input_mode()
  M.set_cursor_style(is_chinese)
  M.state.last_insert_mode = is_chinese
  vim.notify("输入法: " .. (is_chinese and "中文" or "英文"), vim.log.levels.INFO)
end, { desc = "切换输入法" })

-- ============================================
-- 导出全局
-- ============================================

_G.windows_ime = M
