-- Windows IME (Input Method Editor) 控制模块
-- 参考: E:/github/AutoHotkeyScripts/lib/IME.ahk
-- 完全按照 AHK 的方式实现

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
ffi.cdef[[
  typedef void* HWND;
  typedef unsigned long DWORD;
  typedef int BOOL;
  typedef unsigned int UINT;
  typedef long LPARAM;
  typedef long WPARAM;
  typedef long LRESULT;

  typedef struct tagRECT {
    long left;
    long top;
    long right;
    long bottom;
  } RECT;

  typedef struct tagGUITHREADINFO {
    DWORD cbSize;
    DWORD flags;
    HWND hwndActive;
    HWND hwndFocus;
    HWND hwndCapture;
    HWND hwndMenuOwner;
    HWND hwndMoveSize;
    HWND hwndCaret;
    RECT rcCaret;
  } GUITHREADINFO, *PGUITHREADINFO;

  HWND GetForegroundWindow(void);
  DWORD GetWindowThreadProcessId(HWND hWnd, void* lpdwProcessId);
  BOOL GetGUIThreadInfo(DWORD idThread, PGUITHREADINFO pgui);
  LRESULT SendMessageTimeoutW(
    HWND hWnd,
    UINT Msg,
    WPARAM wParam,
    LPARAM lParam,
    UINT fuFlags,
    UINT uTimeout,
    void* lpdwResult
  );

  HWND ImmGetDefaultIMEWnd(HWND hWnd);
]]

-- ============================================
-- 工具函数
-- ============================================

-- 获取焦点窗口句柄 (完全对应 AHK 的 GetFocusedWindow)
function M.get_focused_window()
  local user32 = ffi.load("user32")
  local fore_hwnd = user32.GetForegroundWindow()
  if fore_hwnd == nil then
    return nil
  end

  local thread_id = user32.GetWindowThreadProcessId(fore_hwnd, nil)
  if thread_id == 0 then
    return fore_hwnd
  end

  local gui_info = ffi.new("GUITHREADINFO")
  gui_info.cbSize = ffi.sizeof("GUITHREADINFO")

  local success = user32.GetGUIThreadInfo(thread_id, gui_info)
  if success ~= 0 and gui_info.hwndFocus ~= nil then
    return gui_info.hwndFocus
  end

  return fore_hwnd
end

-- ============================================
-- 核心 API (完全对应 AHK)
-- ============================================

-- GetOpenStatus: 对应 AHK IME.GetOpenStatus()
function M.get_open_status()
  local user32 = ffi.load("user32")
  local imm32 = ffi.load("imm32")
  local hwnd = M.get_focused_window()
  if hwnd == nil then
    return 0
  end

  local ime_wnd = imm32.ImmGetDefaultIMEWnd(hwnd)
  local result = ffi.new("LRESULT[1]")
  local ret = user32.SendMessageTimeoutW(
    ime_wnd,
    WM_IME_CONTROL,
    IMC_GETOPENSTATUS,
    0,
    SMTO_ABORTIFHUNG,
    TIMEOUT,
    result
  )
  if ret == 0 then
    return 0
  end
  return tonumber(result[0])
end

-- SetOpenStatus: 对应 AHK IME.SetOpenStatus()
function M.set_open_status(status)
  local user32 = ffi.load("user32")
  local imm32 = ffi.load("imm32")
  local hwnd = M.get_focused_window()
  if hwnd == nil then
    return false
  end

  local ime_wnd = imm32.ImmGetDefaultIMEWnd(hwnd)
  local status_val = (status == true or status == 1) and 1 or 0

  local result = ffi.new("LRESULT[1]")
  local ret = user32.SendMessageTimeoutW(
    ime_wnd,
    WM_IME_CONTROL,
    IMC_SETOPENSTATUS,
    status_val,
    SMTO_ABORTIFHUNG,
    TIMEOUT,
    result
  )
  return ret ~= 0
end

-- GetConversionMode: 对应 AHK IME.GetConversionMode()
function M.get_conversion_mode()
  local user32 = ffi.load("user32")
  local imm32 = ffi.load("imm32")
  local hwnd = M.get_focused_window()
  if hwnd == nil then
    return 0
  end

  local ime_wnd = imm32.ImmGetDefaultIMEWnd(hwnd)
  local result = ffi.new("LRESULT[1]")
  local ret = user32.SendMessageTimeoutW(
    ime_wnd,
    WM_IME_CONTROL,
    IMC_GETCONVERSIONMODE,
    0,
    SMTO_ABORTIFHUNG,
    TIMEOUT,
    result
  )
  if ret == 0 then
    return 0
  end
  return tonumber(result[0])
end

-- SetConversionMode: 对应 AHK IME.SetConversionMode()
function M.set_conversion_mode(mode)
  local user32 = ffi.load("user32")
  local imm32 = ffi.load("imm32")
  local hwnd = M.get_focused_window()
  if hwnd == nil then
    return false
  end

  local ime_wnd = imm32.ImmGetDefaultIMEWnd(hwnd)
  local result = ffi.new("LRESULT[1]")
  local ret = user32.SendMessageTimeoutW(
    ime_wnd,
    WM_IME_CONTROL,
    IMC_SETCONVERSIONMODE,
    mode,
    SMTO_ABORTIFHUNG,
    TIMEOUT,
    result
  )
  return ret ~= 0
end

-- ============================================
-- 高级功能 (完全对应 AHK)
-- ============================================

-- GetInputMode: 对应 AHK IME.GetInputMode()
-- 直接用 conversion mode 判断
function M.get_input_mode()
  local conv_mode = M.get_conversion_mode()
  return bit.band(conv_mode, 1) == 1
end

-- SetInputMode: 对应 AHK IME.SetInputMode()
function M.set_input_mode(mode)
  if mode then
    M.set_open_status(true)
    M.set_conversion_mode(1025)
  else
    M.set_open_status(false)
  end
  return true
end

-- ToggleInputMode: 对应 AHK IME.ToggleInputMode()
function M.toggle_input_mode()
  M.set_input_mode(not M.get_input_mode())
end

-- 获取状态文本
function M.get_status_text()
  return M.get_input_mode() and "中" or "英"
end

-- ============================================
-- 调试和测试
-- ============================================

function M.debug()
  local bit = require("bit")
  local imm32 = ffi.load("imm32")
  local hwnd = M.get_focused_window()
  print("=== Windows IME 调试 ===")
  print("焦点窗口:", tostring(hwnd))
  print("IME 窗口:", tostring(imm32.ImmGetDefaultIMEWnd(hwnd)))
  print("开启状态:", M.get_open_status(), "(0=关闭, 1=开启)")
  local conv = M.get_conversion_mode()
  print("转换模式:", conv, "(bit 0:", bit.band(conv, 1), ")")
  print("输入模式:", M.get_input_mode() and "中文" or "英文")
  print("====================")
end

function M.test()
  print("=== Windows IME 测试 ===")
  print("LuaJIT:", jit.version)
  M.debug()
end

M.available = true
return M
