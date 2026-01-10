-- Plugin `echasnovski/mini.surround` was renamed to `nvim-mini/mini.surround`.
-- 因为's'键和flash冲突，这里重新定义启动键 s -> gs
return {
	"nvim-mini/mini.surround",
	opts = {
		mappings = {
			add = "gsa", -- 释放 sa
			delete = "gsd", -- 释放 sd
			find = "gsf", -- 释放 sf
			find_left = "gsF",
			highlight = "gsh",
			replace = "gsr", -- 释放 sr
			update_n_lines = "gsn",
		},
	},
}
