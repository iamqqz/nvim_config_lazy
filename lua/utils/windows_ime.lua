-- Windows IME (Input Method Editor) 控制模块
-- 使用 FFI 调用 Windows IMM32 API 控制输入法状态
--
-- 限制：Windows Terminal 使用 TSF 框架，IMM32 API 只能切换不能准确读取状态
-- 结果：当前实现为 Toggle 模式，每次调用会切换输入法状态

-- 仅在原生 Windows 下加载，不兼容 WSL
local is_wsl = false
if vim.fn.has("wsl") == 1 then
	is_wsl = true
elseif vim.fn.filereadable("/proc/version") == 1 then
	local f = io.open("/proc/version", "r")
	if f then
		local content = f:read("*a")
		f:close()
		if content:lower():match("microsoft") then
			is_wsl = true
		end
	end
end

if is_wsl then
	return { available = false }
end

local M = {}

local ffi = require("ffi")
local bit = require("bit")

-- ============================================
-- Windows API 常量
-- ============================================
local WM_IME_CONTROL = 0x0283
local IMC_GETOPENSTATUS = 0x0005
local IMC_SETOPENSTATUS = 0x0006
local IMC_GETCONVERSIONMODE = 0x0001
local IMC_SETCONVERSIONMODE = 0x0002
local SMTO_ABORTIFHUNG = 0x0002
local TIMEOUT = 200

-- ============================================
-- FFI C 定义
-- ============================================
local function load_ffi_defs()
	pcall(function()
		ffi.cdef([[
      typedef void* HWND;
      typedef unsigned long DWORD;
      typedef int BOOL;
      typedef unsigned int UINT;
      typedef long LPARAM;
      typedef long WPARAM;
      typedef long LRESULT;
      HWND GetForegroundWindow(void);
      HWND GetWindow(HWND hWnd, UINT uCmd);
      BOOL IsWindow(HWND hWnd);
      LRESULT SendMessageTimeoutW(
        HWND hWnd, UINT Msg, WPARAM wParam, LPARAM lParam,
        UINT fuFlags, UINT uTimeout, void* lpdwResult
      );
      HWND ImmGetDefaultIMEWnd(HWND hWnd);
    ]])
	end)
end
load_ffi_defs()

-- ============================================
-- 核心函数
-- ============================================

function M.get_focused_window()
	local user32 = ffi.load("user32")
	local fore_hwnd = user32.GetForegroundWindow()
	if not fore_hwnd or fore_hwnd == 0 then
		return nil
	end
	return fore_hwnd
end

function M.is_valid_hwnd(hwnd)
	if not hwnd or hwnd == 0 then
		return false
	end
	return ffi.load("user32").IsWindow(hwnd) ~= 0
end

function M.get_ime_window(hwnd)
	if not M.is_valid_hwnd(hwnd) then
		return nil
	end
	local ime_wnd = ffi.load("imm32").ImmGetDefaultIMEWnd(hwnd)
	if not ime_wnd or ime_wnd == 0 then
		return nil
	end
	return ime_wnd
end

local function send_ime_message(ime_wnd, command, lparam)
	local user32 = ffi.load("user32")
	local result = ffi.new("LRESULT[1]")
	local ret = user32.SendMessageTimeoutW(ime_wnd, WM_IME_CONTROL, command, lparam, SMTO_ABORTIFHUNG, TIMEOUT, result)
	if ret ~= 0 then
		return true, tonumber(result[0])
	end
	return false, 0
end

function M.get_input_mode()
	local conv_mode = 0
	local hwnd = M.get_focused_window()
	if hwnd then
		local ime_wnd = M.get_ime_window(hwnd)
		if ime_wnd then
			local ok, result = send_ime_message(ime_wnd, IMC_GETCONVERSIONMODE, 0)
			conv_mode = ok and result or 0
		end
	end
	if conv_mode == 0 then
		return false
	end
	return bit.band(conv_mode, 1) == 1
end

-- 切换输入法
-- mode: true=中文, false=英文
-- force: 为 true 时强制执行（不判断当前状态）
function M.set_input_mode(mode, force)
	local hwnd = M.get_focused_window()
	if not hwnd then
		return false
	end
	local ime_wnd = M.get_ime_window(hwnd)
	if not ime_wnd then
		return false
	end

	local current = M.get_input_mode()

	-- 只有状态不同时才切换（除非 force=true）
	if current == mode and not force then
		return true
	end

	-- 设置 open_status 和 conversion_mode
	local target_open = mode and 1 or 0
	local target_conv = mode and 1025 or 1024

	local ok1 = send_ime_message(ime_wnd, IMC_SETOPENSTATUS, target_open)
	local ok2 = send_ime_message(ime_wnd, IMC_SETCONVERSIONMODE, target_conv)
	return ok1 and ok2
end

function M.toggle_input_mode()
	M.set_input_mode(not M.get_input_mode())
end

function M.get_status_text()
	return M.get_input_mode() and "中" or "英"
end

M.available = true
return M
