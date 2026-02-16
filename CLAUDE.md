# CLAUDE.md

本文件为 Claude Code (claude.ai/code) 提供在此代码库中工作的指导信息。

## 项目概述

这是一个基于 **LazyVim** (v8) 的个人 Neovim 配置，为现代开发工作流设计，增强了插件支持。适用于 Windows 平台的 Neovim v0.11.5，使用 `lazy.nvim` 插件管理器，采用模块化的 Lua 架构。

## 架构说明

### 入口点和加载顺序

配置遵循 LazyVim 的标准结构：

1. **`init.lua`** - 主入口点，功能包括：
   - 禁用 netrw 以防止与 neo-tree 冲突
   - 设置系统剪贴板集成（可视模式下 `<C-Insert>` 复制）
   - 加载 `config.lazy`（插件管理器引导）
   - 加载 `config.notice`（UI 通知自定义）

2. **`lua/config/lazy.lua`** - 引导 lazy.nvim 并配置插件生态系统：
   - 自动安装 lazy.nvim（如果缺失）
   - 加载 LazyVim 核心插件
   - 从 `lua/plugins/` 导入自定义插件
   - 设置默认配色为 tokyonight
   - 启用自动插件更新检查
   - 禁用若干未使用的 rtp 插件（gzip、netrw 等）

3. **`lua/plugins/`** - 自定义插件配置（自动加载）：
   - `init.lua` - 覆盖 LazyVim 默认设置（当前禁用 Alt+j/k 以避免冲突）
   - `neo-tree.lua` - 文件浏览器配置
   - `visual-multi.lua` - 多光标编辑设置
   - `easy-align.lua` - 文本对齐工具
   - `notice.lua` - Noice.nvim UI 自定义

### 插件管理

**使用 lazy.nvim：**
- 插件在 `lua/plugins/*.lua` 文件中定义
- 每个文件应返回一个表（或表数组）包含插件规格
- 无需手动命令 - lazy.nvim 启动时自动同步

**常用操作（在 Neovim 内部）：**
- `:Lazy` - 打开插件管理器界面
- `:Lazy sync` - 一次性安装/更新/清理插件
- `:Lazy update` - 更新所有插件
- `:Lazy clean` - 移除未使用的插件

### 关键配置文件

**核心配置：**
- `init.lua` - 入口点和全局设置
- `lua/config/lazy.lua` - 插件管理器配置
- `lazyvim.json` - LazyVim 元数据（版本追踪、启用的扩展）

**插件配置：**
- `lua/plugins/init.lua` - LazyVim 覆盖和核心自定义
- `lua/plugins/neo-tree.lua` - 文件树（替代 NERDTree）
- `lua/plugins/visual-multi.lua` - 多光标，使用 `<C-n>` 工作流
- `lua/plugins/easy-align.lua` - 对齐操作符（`ga`）
- `lua/config/notice.lua` - Noice.nvim UI 定位

**状态文件：**
- `lazy-lock.json` - 锁定的插件版本（提交哈希）

## 重要行为说明

### Netrw 冲突预防

Neo-tree 要求禁用 netrw。这在 `init.lua` 中完成：
```lua
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
```

**注意：** 注释表明此方法不足，真正的解决方案是确保 neo-tree 提前加载（通过 `event = "VimEnter"`）。

### 延迟加载策略

- **默认：** 自定义插件立即加载（`lazy.lua` 中的 `lazy = false`）
- **例外：**
  - `vim-easy-align` 在 `VeryLazy` 事件加载
  - `vim-visual-multi` 在启动时加载（注释掉了 `event = "VeryLazy"`）以确保键绑定立即生效

### 键映射冲突

**Alt+j/k 冲突：**
- LazyVim 默认使用 `<M-j>` 和 `<M-k>` 移动行
- vim-visual-multi 想要这些键用于添加光标
- **当前解决方案：** 在 `lua/plugins/init.lua` 中禁用 LazyVim 默认设置，但 visual-multi 现在改用 `<M-Up>` 和 `<M-Down>`

## 主要插件及用法

### 文件导航

**neo-tree.nvim：**
- 切换：`<leader>e`（空格 + e）
- 聚焦：`<leader>o`
- 自动跟随当前文件
- 显示文件状态图标（需要 Nerd Font）

### 多光标编辑

**vim-visual-multi：**
- Leader 键：`\`（通过 `VM_leader` 配置）
- 开始多选：`<C-n>`（选择光标下的单词，重复选择更多）
- 前一个匹配：`<C-m>`
- 向上/向下添加光标：`<M-Up>` / `<M-Down>`（终端安全的替代 Ctrl+Up/Down）
- 全选匹配：`<A-n>`
- 退出：`<Esc>`

### 文本对齐

**vim-easy-align：**
- 触发：`ga`（普通或可视模式）
- 工作流：选择行 → `ga` → 输入对齐字符（如 `=`、`:`、`,`）

### UI 增强

**Noice.nvim：**
- 命令行位于底部中央
- 消息显示在左上角
- 预设：底部搜索、命令面板、长消息分割

### AI 集成

**已启用的 LazyVim 扩展：**
- `lazyvim.plugins.extras.ai.avante` - Avante AI 助手
- `lazyvim.plugins.extras.ai.claudecode` - Claude Code 集成

查看 `lazyvim.json` 了解当前启用的扩展列表。

#### Avante AI 助手使用

Avante 已配置支持多个 AI 提供商：

**配置位置：** `lua/plugins/avante.lua`
**默认提供商：** DeepSeek

**已配置的提供商：**

| 提供商 | 代码名 | 模型 | 环境变量 |
|--------|--------|------|----------|
| DeepSeek | `deepseek` | deepseek-chat | `DEEPSEEK_API_KEY` |
| 通义千问 | `qwen` | qwen-plus | `DASHSCOPE_API_KEY` |
| 智谱 GLM | `zhipu` | glm-4-plus | `ZHIPU_API_KEY` |
| Moonshot | `moonshot` | moonshot-v1-128k | `MOONSHOT_API_KEY` |
| Claude | `claude` | claude-sonnet-4-20250514 | `ANTHROPIC_API_KEY` |
| OpenAI | `openai` | gpt-4o | `OPENAI_API_KEY` |

**切换提供商：**
- 修改 `lua/plugins/avante.lua` 中的 `provider` 字段
- 例如：`provider = "qwen"` 使用通义千问

**API 密钥设置（Windows）：**
在 PowerShell 中设置环境变量：
```powershell
# 通义千问
[System.Environment]::SetEnvironmentVariable('DASHSCOPE_API_KEY', 'your-key', 'User')

# 智谱
[System.Environment]::SetEnvironmentVariable('ZHIPU_API_KEY', 'your-key', 'User')

# DeepSeek
[System.Environment]::SetEnvironmentVariable('DEEPSEEK_API_KEY', 'your-key', 'User')

# Moonshot
[System.Environment]::SetEnvironmentVariable('MOONSHOT_API_KEY', 'your-key', 'User')
```

**使用方法：**
- `<leader>aa` - 打开 Avante 侧边栏
- `:AvanteChat` - 开始聊天会话
- `:AvanteEdit` - AI 编辑当前选择
- `:AvanteExplain` - 解释当前代码

**规则文件位置：**
- 用户配置目录：`~/.config/nvim/avante/rules/`
- Windows 路径：`C:\Users\<username>\AppData\Local\nvim-data\avante\rules\`
- 项目配置目录：`lua/config/avante/rules/`（已创建）

## 系统要求

### 字体要求

此配置广泛使用 Nerd Font 图标。没有合适的字体，图标会显示为 `�`（菱形问号）。

**设置（Windows）：**
1. 下载 Nerd Font（如 JetBrainsMono Nerd Font、FiraCode Nerd Font）
2. 在 Windows 中安装字体
3. 配置终端使用 Nerd Font
4. 重启终端和 Neovim

**WSL 用户：** 需在 Windows 和 WSL 环境中都安装 Nerd Font：
```bash
sudo mv ~/fonts/*.ttf /usr/local/share/fonts/
sudo fc-cache -fv
```

### Neovim 版本

要求 Neovim v0.11.5 或更高版本。检查方法：
```bash
nvim --version
```

## 开发工作流

### 添加新插件

1. 在 `lua/plugins/` 中创建新文件（如 `lua/plugins/my-plugin.lua`）
2. 返回插件规格表：
   ```lua
   return {
     "author/plugin-name",
     opts = {
       -- 插件选项
     }
   }
   ```
3. 重启 Neovim 或运行 `:Lazy sync`

### 修改键映射

- **对于插件：** 编辑 `lua/plugins/` 中的插件配置文件
- **对于 LazyVim 默认设置：** 在 `lua/plugins/init.lua` 中设置键为 `false` 以覆盖

### 调试

- 检查插件状态：`:Lazy`
- 检查已加载模块：`:lua print(vim.inspect(package.loaded))`
- 检查键映射冲突：`:map <key>`（如 `:map <M-j>`）
- 查看插件加载时间：`:Lazy profile`
- 查看 LazyVim 配置：`:LazyExtras`（显示已启用/可用的扩展）

### 会话恢复

LazyVim 包含 `persistence.nvim` 用于会话管理：
- 如果没有文件参数，最后的会话会自动恢复
- 手动恢复：`:lua require("persistence").load()`

## 配置理念

**来自 SETUP_LOG.md：**
此配置从头开始使用 LazyVim 重建，以确保：
- 与现代 Neovim 版本（v0.11.5+）兼容
- 通过 lazy.nvim 清晰管理插件
- 通过 LazyVim 合理的默认设置减少配置负担
- 模块化组织以便于维护

**迁移说明：** 先前的配置使用 vim-plug 和 vimscript。当前设置是纯 Lua 配合 lazy.nvim。
