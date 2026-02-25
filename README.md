## LazyVim
这是我的neovim配置，目录链接方式到当前这个目录；
使用LazyVIM，当前版本(目前最新的)
`
NVIM v0.11.5
Build type: Release
LuaJIT 2.1.1741730670
Run ":verbose version" for more info
`

LazyVim
`
        dir     C:/Users/qiaozhu/AppData/Local/nvim-data/lazy/LazyVim
        url     https://github.com/LazyVim/LazyVim
        version 15.13.0
        tag     stable
        branch  main
        commit  28db03f
        readme  README.md
        help    |LazyVim.txt|
`

最终选定LazyVim还是减少折腾，毕竟只是有些店不爽；不像其他的方案是配置插件配置不好就不能用；

修改记录：
### 2026-01-09 基本定好了，不折腾其他版本了

### 2026-02-01 拼写检查的修改：
E:\config_and_data\nvim-data\lazy\LazyVim\lua\lazyvim\config\autocmds.lua
```lua
-- wrap and check for spell in text filetypes
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("wrap_spell"),
  pattern = { "text", "plaintex", "typst", "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    -- vim.opt_local.spell = true
  end,
})

```

###  2026-02-21 snacks rename 和move的路径问题（丢失第一个字符）
E:/config_and_data/nvim_config_lazy/.nvim-data/lazy/snacks.nvim/lua/snacks/rename.lua
```lua

  -- BUG 修复：Windows 路径处理问题
  --
  -- 问题场景示例：
  --   打开 E:/ 盘，cwd = E:/ (normalize 后为 E:/，有尾斜杠)
  --   文件路径: E:/tmp/file.txt (normalize 后无尾斜杠)
  --
  -- 原代码问题：
  --   root = "E:/"  (长度 3，有尾斜杠)
  --   from = "E:/tmp/file.txt"
  --   from:find(root, 1, true) = 1 ✓ 匹配
  --   extra = from:sub(#root + 2) = from:sub(5)
  --   位置: E=1, :=2, /=3, t=4, m=5, ...
  --   结果: "mp/file.txt" ← 丢失了第一个字符 't'！
  --
  -- 原因：root 有尾斜杠 /，长度 3，#root + 2 = 5，跳过了字符 4 的 't'
  --
  -- 修复方法：移除 root 的尾斜杠（兼容 Windows \ 和 Linux /）
  --
  local root = svim.fs.normalize(vim.fn.getcwd(0))
  root = root:gsub("[/\\]$", "")  -- 移除尾斜杠: "E:/" → "E:", "/home/user/" → "/home/user"

  if from:find(root .. "/", 1, true) ~= 1 then
    -- file is outside cwd, use its parent dir as root
    root = vim.fs.dirname(from)
  end

  -- 修复后：root = "E:" (长度 2)
  -- extra = from:sub(4) = "tmp/file.txt" ✓ 正确！
  local extra = from:sub(#root + 2)


```
```
```

### 2026-02-21 

粘贴 ffmpeg -i  1\1000 -frame_pts 1 -q:v 2 "output_d.jpg"

