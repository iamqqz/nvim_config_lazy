return {
	{
		"Bekaboo/dropbar.nvim",
		event = "LazyFile",
		config = function()
			require("dropbar").setup()
		end,
	},
}
