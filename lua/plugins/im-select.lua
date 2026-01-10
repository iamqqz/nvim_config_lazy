return {
  "keaising/im-select.nvim",
  event = "VeryLazy",
  config = function()
    -- This setup only applies when running in Neovide
    if vim.g.neovide then
      local status, im_select = pcall(require, "im_select")

      if not status then
        vim.notify(
          "FATAL: Failed to load 'im_select' module. Please check plugin installation.",
          vim.log.levels.ERROR
        )
        return
      end

      vim.notify("SUCCESS: Configuring keaising/im-select.nvim for Neovide.", vim.log.levels.INFO)

      -- This plugin version automates IME switching via a setup option.
      -- We just need to enable it. No manual autocommands are needed.
      im_select.setup({
        -- Automatically switch back to the previous input method
        -- when leaving insert mode.
        set_previous_im = true,

        -- On Windows, the default English IM is usually '1033'.
        -- You can uncomment this if the plugin has trouble finding your English IM.
        -- default_im_select = "1033"
      })
    end
  end,
}
