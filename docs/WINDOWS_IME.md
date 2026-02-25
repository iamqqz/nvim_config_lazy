# Neovim Windows IME 配置说明

## 你的 Neovim 已经在使用 LuaJIT!

```bash
$ nvim --version
NVIM v0.11.5
LuaJIT 2.1.1741730670
```

**官方 Neovim 从 v0.9 开始就内置 LuaJIT**，所以不需要切换版本！

---

## 功能实现

### 1. 获取输入法状态
```lua
local ime = require("utils.windows_ime")
local is_chinese = ime.get_input_mode()  -- true=中文, false=英文
```

### 2. 设置输入法状态
```lua
ime.set_input_mode(true)   -- 切换到中文
ime.set_input_mode(false)  -- 切换到英文
ime.toggle_input_mode()     -- 切换
```

### 3. Normal 模式自动切英文
在 `InsertLeave` 自动命令中自动调用

### 4. Insert 模式恢复状态
在 `InsertEnter` 自动命令中恢复上次状态

### 5. 光标随状态变化
- 中文: 竖线光标 (红色)
- 英文: 块状光标 (蓝色)

---

## 测试方法

在 Neovim 中运行:
```vim
:luafile lua/tests/test_windows_ime.lua
```

或使用命令:
```vim
:IMEToggle   -- 手动切换
:IMEStatus   -- 查看状态
:IMETest     -- 运行测试
```

---

## 核心实现 (参考 AHK)

| AHK | Lua FFI |
|-----|---------|
| `DllCall("imm32\ImmGetDefaultIMEWnd")` | `imm32.ImmGetDefaultIMEWnd(hwnd)` |
| `DllCall("SendMessageTimeoutW", 0x283, 0x5, ...)` | `SendMessageTimeoutW(..., IMC_GETOPENSTATUS, ...)` |
| `DllCall("SendMessageTimeoutW", 0x283, 0x6, ...)` | `SendMessageTimeoutW(..., IMC_SETOPENSTATUS, ...)` |

---

## 使用 LuaJIT 的影响

### ✅ 好处
- **更快的执行速度** - LuaJIT 比 PUC Lua 快很多
- **FFI 支持** - 可以直接调用 C 库
- **完全兼容** - 官方 Neovim 已经内置

### ⚠️ 注意事项
- **无负面影响** - LuaJIT 是 Neovim 的标准配置
- **插件兼容** - 所有 Neovim 插件都支持 LuaJIT
- **无需切换** - 你已经在使用了！

---

## 文件结构

```
lua/
├── utils/
│   └── windows_ime.lua       -- FFI 封装
├── plugins/
│   └── windows_ime.lua       -- Neovim 集成
└── tests/
    └── test_windows_ime.lua  -- 测试脚本
```
