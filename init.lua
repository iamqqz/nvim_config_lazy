require("config.lazy")

-- 冲突(有swap文件时发现提示中有乱码)
if vim.fn.has("win32") then
	vim.cmd("language time C")
	-- vim.cmd('language messages C')
end

-- 加载 Terminal (非 GUI) 专属配置
require("config.terminal")
-- 加载 Neovide 专属配置
require("config.neovide")
require("config.kcommand")

require("telescope").load_extension("project")
