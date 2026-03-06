-- 禁用自动启动，除非手动执行 :LspStart
vim.g.lsp_auto_start = false

-- 在这个文件中才有效，在入口的init.lua中无效
vim.opt.clipboard = ""

-- 拼写检查默认关闭
-- 参考 nvim-data\lazy\LazyVim\lua\lazyvim\config\autocmds.lua
-- 注意：LazyVim 的 wrap_spell autocmd 会在 FileType 事件时覆盖此设置
-- 因此需要直接修改 LazyVim 源码中的 autocmds.lua 来禁用
vim.opt.spell = false
