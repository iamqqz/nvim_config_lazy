require("config.lazy")

if vim.fn.has("win32") then
	-- 加载 Windows IME 自动切换
	require("config.windows_ime")
	-- 让 gf 识别 Windows 绝对路径
	vim.opt.isfname:append(":")
	-- 让 gf 识别 Windows 绝对路径
	vim.opt.isfname:append(":")
	-- swap文件冲突提示乱码
	-- vim.cmd("language time C")
end

-- 加载 Terminal (非 GUI) 专属配置
require("config.terminal")
-- 加载 Neovide 专属配置
require("config.neovide")
require("config.kcommand")

require("telescope").load_extension("project")
