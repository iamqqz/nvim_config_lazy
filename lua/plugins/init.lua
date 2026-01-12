-- /lua/plugins/init.lua
-- This file is loaded by lazy.nvim to load your custom plugins.
-- You can create other files in this directory and return your plugin
-- tables from them to keep your configuration organized.

return {
	-- Add your custom plugins here
	-- Example:
	-- {
	--   "folke/which-key.nvim",
	--   event = "VeryLazy",
	--   opts = {
	--     -- your options
	--   }
	-- }
	-- 覆盖 LazyVim 默认的行移动快捷键，为 visual-multi 插件腾出 Alt+j/k
	--[[
	{
		"LazyVim/LazyVim",
		opts = {
			-- 禁用默认的 Alt+j 和 Alt+k 快捷键
			-- 并不起作用,问题是多行编辑插件没有及时启动,启动后其实可以绑定的,暂时先绑定到其他键来解决
			keys = {
				{ "<M-j>", false }, -- 禁用 Alt+j
				{ "<M-k>", false }, -- 禁用 Alt+k
			},
		},
	},
  --]]
}
