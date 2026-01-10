require("config.lazy")

-- 加载 Terminal (非 GUI) 专属配置
require("config.terminal")
-- 加载 Neovide 专属配置
require("config.neovide")
require("config.kcommand")

require("telescope").load_extension("project")
