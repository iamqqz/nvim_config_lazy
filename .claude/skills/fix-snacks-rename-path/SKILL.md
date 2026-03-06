---
name: fix-snacks-rename-path
description: 修复 snacks.nvim 的 rename/move 在 Windows 下丢失路径首字符的问题
user-invocable: true
---

# 修复 Snacks Rename 路径问题

## 问题描述

在 Windows 下使用 snacks.nvim 的文件重命名功能时，当工作目录是盘符根目录（如 `E:/`）时，新文件名会丢失第一个字符。

**复现场景**：
1. 打开 `E:/` 盘下的文件（如 `E:/tmp/file.txt`）
2. 执行重命名操作
3. 默认显示的新文件名变成 `mp/file.txt`（丢失了 `t`）

## 问题原因

`vim.fs.normalize()` 在 Windows 盘符根目录下会返回带尾斜杠的路径（如 `E:/`），但文件路径不带尾斜杠。

原代码计算相对路径时：
```lua
local root = "E:/"      -- 长度 3
local from = "E:/tmp/file.txt"
local extra = from:sub(#root + 2)  -- = from:sub(5) = "mp/file.txt"
```

字符位置：`E=1, :=2, /=3, t=4, m=5, ...`

`#root + 2 = 5`，导致跳过了字符 4 的 `t`。

## 目标文件

```
E:/config_and_data/nvim_config_lazy/.nvim-data/lazy/snacks.nvim/lua/snacks/rename.lua
```

## 修改内容

找到第 33-40 行的代码：

**修改前：**
```lua
local root = svim.fs.normalize(vim.fn.getcwd(0))

if from:find(root, 1, true) ~= 1 then
  -- file is outside cwd, use its parent dir as root
  root = vim.fs.dirname(from)
end

local extra = from:sub(#root + 2)
```

**修改后：**
```lua
-- BUG 修复：Windows 路径处理问题
--
-- 问题场景示例：
--   打开 E:/ 盘，cwd = E:/ (normalize 后为 E:/，有尾斜杠)
--   文件路径: E:/tmp/file.txt (normalize 后无尾斜杠)
--
-- 原代码问题：
--   root = "E:/"  (长度 3，有尾斜杠)
--   from = "E:/tmp/file.txt"
--   from:find(root, 1, true) = 1 ✓ 匹配
--   extra = from:sub(#root + 2) = from:sub(5)
--   位置: E=1, :=2, /=3, t=4, m=5, ...
--   结果: "mp/file.txt" ← 丢失了第一个字符 't'！
--
-- 原因：root 有尾斜杠 /，长度 3，#root + 2 = 5，跳过了字符 4 的 't'
--
-- 修复方法：移除 root 的尾斜杠（兼容 Windows \ 和 Linux /）
--
local root = svim.fs.normalize(vim.fn.getcwd(0))
root = root:gsub("[/\\]$", "")  -- 移除尾斜杠: "E:/" → "E:", "/home/user/" → "/home/user"

if from:find(root .. "/", 1, true) ~= 1 then
  -- file is outside cwd, use its parent dir as root
  root = vim.fs.dirname(from)
end

-- 修复后：root = "E:" (长度 2)
-- extra = from:sub(4) = "tmp/file.txt" ✓ 正确！
local extra = from:sub(#root + 2)
```

## 执行步骤

1. 读取目标文件 `rename.lua`
2. 找到 `local root = svim.fs.normalize(vim.fn.getcwd(0))` 这一行（约第 33 行）
3. 在其后添加 `root = root:gsub("[/\\]$", "")`
4. 将 `if from:find(root, 1, true)` 改为 `if from:find(root .. "/", 1, true)`
5. 保存文件

## 注意事项

- **snacks.nvim 更新会覆盖此修改**：每次更新插件后需要重新执行此 skill
- 此 bug 是 Windows 特有问题，Linux/macOS 不受影响
- 修复兼容两种路径分隔符（`/` 和 `\`）
