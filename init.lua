require("config.lazy")

-- Windows: 使用 PowerShell 作为 shell，自动处理 GBK↔UTF-8 转换
if vim.fn.has("win32") then
	vim.o.shell = "powershell"
	vim.o.shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command"
	vim.o.shellquote = '"'
	vim.o.shellxquote = ""
	vim.cmd("language time C")
end

-- 加载 Terminal (非 GUI) 专属配置
require("config.terminal")
-- 加载 Neovide 专属配置
require("config.neovide")
require("config.kcommand")

require("telescope").load_extension("project")
