# Windows IME 自动切换 - 阶段性总结

## 项目概述

为 Neovim 实现 Windows 下的输入法自动切换功能：
- Normal 模式 → 英文
- Insert 模式 → 恢复上次输入法状态

## 核心文件

| 文件 | 功能 |
|------|------|
| `lua/utils/windows_ime.lua` | IMM32 API 封装，核心实现 |
| `lua/config/windows_ime.lua` | Neovim 自动命令和用户命令 |

## 技术原理

### IMM32 API

使用 FFI 调用 Windows IMM32 API：

```lua
-- 获取 IME 窗口
ImmGetDefaultIMEWnd(hwnd)

-- 发送控制消息
SendMessageTimeoutW(ime_wnd, WM_IME_CONTROL, command, lparam, ...)

-- 设置状态
IMC_SETOPENSTATUS = 0x0006      -- 开关状态 (0=英文, 1=中文)
IMC_SETCONVERSIONMODE = 0x0002  -- 转换模式 (1024=英文, 1025=中文)
```

### Conversion Mode

- `1024` (0x400) = 英文模式
- `1025` (0x401) = 中文模式
- bit 0 决定中英文：`bit.band(conv_mode, 1) == 1` 为中文

## 已知限制

### Windows Terminal TSF 框架问题

Windows Terminal 使用 **TSF (Text Services Framework)** 框架，而非传统的 IMM32 API。

**影响**：
1. **读取状态不准确** - `IMM32` 读取的状态与实际 TSF 状态不同步
2. **设置会触发切换** - 调用 `IMM32` 设置 API 会触发输入法切换，但读取的结果是 IMM32 的状态

**结果**：当前实现为 **Toggle 模式**，每次调用 `set_input_mode` 会切换输入法，而不是设置到目标状态。

## 实际行为

```
启动 Nvim (中文)
  → 启动时调用 set_input_mode(英文)
  → IMM32 状态变为英文
  → TSF 实际状态不变，仍为中文
  → 用户看到：中文 ❌

中文 Insert → Esc (InsertLeave)
  → 调用 set_input_mode(英文)
  → Toggle: 英文 ↔ 中文，实际可能变成中文
  → 用户看到：可能没变或变中文 ❌

之后 i 进入 Insert (InsertEnter)
  → last_insert_mode 被记录为某种状态
  → 恢复时调用 set_input_mode(记录的状态)
  → Toggle 行为：与实际状态相反时才切换
  → 用户看到：似乎能工作了 ✅
```

## 用户命令

| 命令 | 功能 |
|------|------|
| `:IMEToggle` | 手动切换输入法 |
| `:IMEStatus` | 显示当前状态 |
| `:IMEDebug` | 显示详细调试信息 |
| `:IMEOpenLog` | 打开日志文件 |

## 键映射

| 按键 | 功能 |
|------|------|
| `Ctrl-\` | 显示 IME 调试信息 |

## 日志

日志文件位置：`~/AppData/Local/nvim-data/ime_logs/nvim_ime_debug.log`

只记录核心状态转换：
```
[HH:MM:SS] [INFO] ======================================
[HH:MM:SS] [INFO] Neovim 启动
[HH:MM:SS] [INFO] 配置加载完成
[HH:MM:SS] [INFO] 切换: 中文->英文 (ok=true)
[HH:MM:SS] [INFO] 切换: 英文->中文 (ok=true)
```

## 可能的解决方案

### 1. 使用其他终端

使用支持 IMM32 的终端，如：
- ConEmu
- mintty
- 传统 cmd.exe

### 2. 使用键盘模拟

模拟系统 IME 快捷键（如 Ctrl+Space）：
- 需要配置系统快捷键
- 不同输入法快捷键可能不同

### 3. 使用外部工具

使用 `im-select.exe` 等工具（切换键盘布局而非输入法状态）

## 下一步方向

1. 研究 TSF API 的使用方式（需要 COM 接口）
2. 寻找能获取 Windows Terminal 实际 IME 状态的方法
3. 考虑使用 Neovim 的远程插件功能在 Python 中调用更完整的 Windows API

## 参考资料

- [Emacs 28 Windows IME 实现](https://emacs-china.org/t/emacs-28-0-windows/12350)
- [IMM32 API 文档](https://learn.microsoft.com/en-us/windows/win32/intl/input-method-manager)
- [TSF 文档](https://learn.microsoft.com/en-us/windows/win32/tsf/text-services-framework)
