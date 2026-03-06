---
name: disable-lazyvim-spell
description: 禁用 LazyVim 的拼写检查功能（修改 LazyVim 源码）
user-invocable: true
---

# 禁用 LazyVim 拼写检查

## 背景

LazyVim 默认会为 `text`, `plaintex`, `typst`, `gitcommit`, `markdown` 等文件类型开启拼写检查。

通过配置文件（如 `vim.opt.spell = false`）无法覆盖这个行为，因为 LazyVim 使用 `vim.opt_local.spell = true` 在 FileType 事件时设置，会覆盖全局配置。

**唯一解决方案**：直接修改 LazyVim 源码。

## 目标文件

```
// windows
C:/Users/qiaozhu/AppData/Local/nvim-data/lazy/LazyVim/lua/lazyvim/config/autocmds.lua

// Ubuntu
/home/umohe/.config/nvim/.nvim-data/lazy/LazyVim/lua/lazyvim/config/autocmds.lua
```

## 修改内容

找到 `wrap_spell` autocmd 定义（约第 97-105 行）：

**修改前：**
```lua
-- wrap and check for spell in text filetypes
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("wrap_spell"),
  pattern = { "text", "plaintex", "typst", "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})
```

**修改后：**
```lua
-- wrap and check for spell in text filetypes
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("wrap_spell"),
  pattern = { "text", "plaintex", "typst", "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    -- vim.opt_local.spell = true  -- 已禁用，拼写检查默认关闭
  end,
})
```

## 执行步骤

1. 读取目标文件 `autocmds.lua`
2. 找到 `vim.opt_local.spell = true` 这一行
3. 将其注释掉，添加说明注释
4. 保存文件

## 注意事项

- **LazyVim 更新会覆盖此修改**：每次运行 `:Lazy update` 后需要重新执行此 skill
- 可以手动开启拼写检查：`:set spell` 或使用 LazyVim 默认快捷键 `<leader>us`
- 如需恢复，取消注释即可
