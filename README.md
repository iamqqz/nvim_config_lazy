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

### new

