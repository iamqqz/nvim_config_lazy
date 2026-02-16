# Avante 规则 - Neovim 配置项目

本项目是一个基于 **LazyVim** 的个人 Neovim 配置。遵循以下规则进行代码修改和建议。

## 项目架构

### 核心原则
1. **模块化设计**：所有插件配置在 `lua/plugins/` 目录中独立管理
2. **LazyVim 优先**：尽量使用 LazyVim 内置功能，避免重复造轮
3. **Lua 原生**：配置使用纯 Lua，不使用 Vimscript
4. **延迟加载**：插件按需加载以优化启动时间

### 配置文件职责
- `init.lua` - 仅包含引导代码，加载其他配置模块
- `lua/config/lazy.lua` - 插件管理器配置
- `lua/plugins/*.lua` - 各插件的独立配置文件

## 代码规范

### 插件配置格式
```lua
return {
  "author/plugin-name",
  dependencies = { ... },
  opts = {
    -- 插件选项
  },
  keys = {
    -- 键映射
  },
}
```

### 键映射规范
- 使用 `<leader>` 前缀的键位在 LazyVim 命名空间中
- 插件键映射放在插件的配置文件中
- 全局键覆盖放在 `lua/plugins/init.lua` 中

### 命名约定
- 配置文件：小写字母和连字符，如 `neo-tree.lua`
- 变量：蛇形命名法（snake_case）
- 常量：全大写（UPPER_CASE）

## 修改指南

### 添加新插件
1. 在 `lua/plugins/` 创建新文件
2. 检查是否已有 LazyVim extra 可用
3. 使用 `opts = {}` 传递配置，而非 `config = function()`
4. 设置合理的 `event` 或 `cmd` 触发器实现延迟加载

### 禁用 LazyVim 默认设置
- 在 `lua/plugins/init.lua` 中设置键为 `false`
- 例如：`vim.keymap.set("n", "<M-j>", false)`

### 调试配置
- 使用 `:Lazy` 查看插件状态
- 使用 `:lua print(vim.inspect(...))` 调试 Lua 值
- 使用 `:map <key>` 检查键映射冲突

## 重要注意事项

1. **Netrw 冲突**：配置已禁用 netrw，使用 neo-tree 替代
2. **Nerd Font**：UI 依赖 Nerd Font 图标
3. **兼容性**：要求 Neovim v0.11.5+
4. **会话管理**：使用 LazyVim 内置的 persistence.nvim

## AI 辅助规则

当在此项目中工作时：
- 优先建议模块化解决方案
- 避免创建不必要的抽象层
- 保持配置简洁可读
- 说明修改原因（注释）
- 考虑与 LazyVim 更新的兼容性
