-- Terminal (非 GUI) 专属配置
-- 当检测到 Neovim 在终端环境下运行时 (例如: Windows Terminal, Alacritty 等),
-- 此文件中的设置才会被应用。
if not vim.g.neovide then
	-- vim.notify("Terminal-specific config loaded!", vim.log.levels.INFO)

	--nvim接管了鼠标，因此选中动作是nvim的visual模式，而普通的终端选中是终端的选中行为；
	--因此选中后复制需要交给nvim
	vim.keymap.set("v", "<C-Insert>", '"+y')
	-- 你可以在这里添加任何你想要的终端专属配置
	-- 例如:

	-- 1. 设置终端下的配色方案
	-- vim.cmd.colorscheme "catppuccin-mocha"

	-- 2. 终端下的字体通常由终端模拟器本身设置, 而不是由 Neovim 设置,
	--    所以这里一般不需要设置 'guifont'。

	-- 3. 如果你在终端下也使用 im-select, 可以在这里配置它的行为。
	--    注意: 终端下的输入法切换可能不如在 Neovide 中稳定。
	--    local status, im_select = pcall(require, "im_select")
	--    if status then
	--      im_select.setup({
	--        set_previous_im = true,
	--      })
	--    end
end
