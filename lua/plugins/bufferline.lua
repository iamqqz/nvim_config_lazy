-- ～/.config/nvim/lua/plugins/ui.lua
return {
	{
		"akinsho/bufferline.nvim",
		version = "*", -- 确保 ≥ v4.0
		dependencies = "nvim-tree/nvim-web-devicons",
		opts = {
			options = {
				mode = "buffers",
				show_buffer_close_icons = false,
				show_close_icon = false,
			},
		},
	},
}
