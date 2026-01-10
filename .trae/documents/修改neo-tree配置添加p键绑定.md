我需要修改neo-tree的配置文件，添加一个自定义键绑定，实现将光标移动到当前节点父节点的功能，类似于NERDTree中的p命令。

步骤：

1. 打开neo-tree配置文件：`e:\halvyet\dailydoc\conf_and_data\user_home_cfg\vimfiles\nvim_config_lazy\lua\plugins\neo-tree.lua`
2. 在window\.mappings部分添加p键绑定，使用自定义函数来实现光标移动到父节点的功能
3. 保存配置文件

修改后的配置将在window\.mappings中添加：

```lua
["p"] = function(state)
    local node = state.tree:get_node()
    if node and node.parent and node.parent.id ~= node.id then
        state.commands.select({ state = state, node
```

