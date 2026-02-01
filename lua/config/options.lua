-- 禁用自动启动，除非手动执行 :LspStart
vim.g.lsp_auto_start = false

-- 在这个文件中才有效，在入口的init.lua中无效
vim.opt.clipboard = ""

-- 拼写检查默认关闭
-- 参考 nvim-data\lazy\LazyVim\lua\lazyvim\config\autocmds.lua
vim.opt.spell = false
