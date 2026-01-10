-- lua/plugins/easy-align.lua
-- 代码对齐插件

return {
  "junegunn/vim-easy-align",
  event = "VeryLazy",
  -- 使用 config 函数来确保映射正确设置
  config = function()
    -- 为 EasyAlign 创建映射
    vim.keymap.set("n", "ga", "<Plug>(EasyAlign)", { desc = "对齐操作 (EasyAlign)" })
    vim.keymap.set("x", "ga", "<Plug>(EasyAlign)", { desc = "对齐操作 (EasyAlign)" })
  end,
}
