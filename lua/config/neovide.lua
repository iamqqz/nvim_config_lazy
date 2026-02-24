-- Neovide GUI 专属配置
-- 当检测到 Neovide 环境时，此文件中的设置才会被应用
if vim.g.neovide then
	print("Neovide GUI apecified config loaded!")

	-- 1. 字体设置
	-- 请根据你系统中安装的字体进行修改
	-- 推荐使用 Nerd Fonts 字体以获得更好的图标支持
	-- 格式: "字体名称:h<字号>"
	-- 例如: "JetBrainsMono Nerd Font:h12", "FiraCode Nerd Font:h11"
	vim.o.guifont = "JetBrainsMono Nerd Font:h12"

	-- 2. 光标动画
	-- 让光标移动更平滑
	vim.g.neovide_cursor_animation_length = 0.08
	vim.g.neovide_cursor_trail_size = 0.3

	-- 3. 滚动动画
	-- 使滚动操作（如 Ctrl+d, Ctrl+u）产生动画效果
	vim.g.neovide_scroll_animation_length = 0.1

	-- 4.视觉效果
	-- 背景不透明度 (0.0 完全透明, 1.0 完全不透明)
	vim.g.neovide_opacity = 0.77

	-- 窗口模糊 (仅在 macOS 和 Windows 上支持)
	-- vim.g.neovide_transparency_blur = true

	-- 窗口边距
	vim.g.neovide_padding_top = 8
	vim.g.neovide_padding_bottom = 8
	vim.g.neovide_padding_right = 8
	vim.g.neovide_padding_left = 8

	-- 6. 其他 Neovide 设置
	-- 在打字时隐藏鼠标
	vim.g.neovide_hide_mouse_when_typing = true

	-- shift/ctrl insert
	-- Ctrl + Insert: 复制到系统剪贴板 (Visual 模式)
	vim.keymap.set("v", "<C-Insert>", '"+y')

	-- Shift + Insert: 从系统剪贴板粘贴 (支持 Normal, Insert, Command 等模式)
	vim.keymap.set({ "n", "v", "s", "x", "o", "i", "l", "c", "t" }, "<S-Insert>", "<C-R>+")

	-- 全屏模式
	-- vim.g.neovide_fullscreen = true

	-- 设置缩放比例, 适应 HiDPI 屏幕
	-- vim.g.neovide_scale_factor = 1.0
end
