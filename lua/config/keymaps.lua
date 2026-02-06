-- 删除 LazyVim 默认的 H/L 绑定
vim.keymap.del("n", "H")
vim.keymap.del("n", "L")

-- 恢复原生功能
vim.keymap.set("n", "H", "H", { desc = "Jump to top of screen" })
vim.keymap.set("n", "L", "L", { desc = "Jump to bottom of screen" })

-- (可选) 将 Buffer 切换重新绑定到 [b 和 ]b (这是 LazyVim 默认也提供的备份方案)
vim.keymap.set("n", "[b", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
vim.keymap.set("n", "]b", "<cmd>bnext<cr>", { desc = "Next Buffer" })
vim.keymap.set("n", "<M-h>", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
vim.keymap.set("n", "<M-l>", "<cmd>bnext<cr>", { desc = "Next Buffer" })

-- 默认a-j a-k a-h a-l 是移动文本(行)
--

vim.keymap.set("n", "Y", "y$")
-- Use appropriate system clipboard register based on platform
local sys_reg = (vim.fn.has("win32") == 1 or vim.fn.isdirectory("/mnt/c") == 1) and '"+' or '"*'
vim.keymap.set("n", "<space>y", sys_reg .. "y", { desc = "Copy motion to system clipboard" })
vim.keymap.set("n", "<space>yy", sys_reg .. "yy", { desc = "Copy line to system clipboard" })
vim.keymap.set("n", "<space>Y", sys_reg .. "y$", { desc = "Copy to line end to system clipboard" })
vim.keymap.set("v", "<space>y", sys_reg .. "y", { desc = "Copy selection to system clipboard" })

-- ～/.config/nvim/lua/config/keymaps.lua
vim.keymap.set("n", "<leader>bb", function()
	require("bufferline").pick()
end, { desc = "Pick buffer (visual hints)" })
