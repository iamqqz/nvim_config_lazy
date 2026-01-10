-- lua/plugins/visual-multi.lua
-- 多光标/多行编辑插件

return {
	"mg979/vim-visual-multi",
	branch = "master",
	-- event = "VeryLazy", -- 移除此行，让插件在启动时加载
	init = function()
		-- 这个插件主要通过全局变量进行配置
		-- 我们在这里根据用户的旧配置进行设置
		vim.g.VM_leader = "\\\\" -- 使用'\\'作为此插件的leader键，以避免冲突
		vim.g.VM_maps = {
			["Find Under"] = "<C-n>",
			["Find Subword Under"] = "<C-n>",
			["Find Previous"] = "<C-m>", -- 使用 C-m 作为向上查找
			-- 注意: <C-Up> 和 <C-Down> 经常被终端或tmux拦截，导致在Neovim中无效。
			-- 我们将它们更改为 Alt+k 和 Alt+j，这组快捷键更可靠。
			-- ["Add Cursor Up"] = "<M-k>",
			-- ["Add Cursor Down"] = "<M-j>",
			["Add Cursor Up"] = "<M-UP>",
			["Add Cursor Down"] = "<M-DOWN>",
			["Select All"] = "<A-n>", -- 使用 Alt-n 全选
		}
	end,
}
