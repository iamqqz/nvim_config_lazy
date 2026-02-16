# Avante Rules Configuration

## Where to Place Rule Files

Avante rule files should be placed in one of the following locations:

### 1. User Configuration Directory (Recommended)
```
~/.config/nvim/avante/rules/
```

On Windows, this would be:
```
C:\Users\<username>\AppData\Local\nvim-data\avante\rules\
```

### 2. LazyVim Configuration Directory (Project-specific)
```
lua/config/avante/rules/
```

This is the location I've created for this configuration.

### 3. Plugin Directory
```
lua/plugins/avante/rules/
```

## Rule File Format

Rule files should be named with `.lua` extension and follow the Avante rule format:

```lua
return {
  name = "my-rule",
  description = "Description of what this rule does",
  trigger = "trigger-pattern",
  action = function(ctx)
    -- rule logic here
  end,
}
```

## Example Rule

Create a file `lua/config/avante/rules/my-first-rule.lua`:

```lua
return {
  name = "format-code",
  description = "Format code using built-in formatter",
  trigger = "format",
  action = function(ctx)
    vim.cmd("normal! gg=G")
  end,
}
```

## Loading Rules

Rules are automatically loaded from the rules directory when Avante starts.

## Documentation

For more information, see:
- [Avante.nvim GitHub](https://github.com/yetone/avante.nvim)
- [Avante Rules Documentation](https://github.com/yetone/avante.nvim/blob/main/docs/rules.md)

