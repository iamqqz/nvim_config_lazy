-- 禁用自动启动，除非手动执行 :LspStart
vim.g.lsp_auto_start = false

-- 在这个文件中才有效，在入口的init.lua中无效
-- 根据平台设置剪贴板：Windows/WSL 使用 unnamedplus，其他平台禁用
if vim.fn.has("win32") == 1 or vim.fn.isdirectory("/mnt/c") == 1 then
	vim.opt.clipboard = "unnamedplus"
else
	vim.opt.clipboard = ""
end

-- 拼写检查默认关闭
-- 参考 nvim-data\lazy\LazyVim\lua\lazyvim\config\autocmds.lua
vim.opt.spell = false
