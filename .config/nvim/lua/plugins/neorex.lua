return {
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = vim.g.neorex and "neorex" or nil },
  },
  {
    "folke/noice.nvim",
    opts = vim.g.neorex
        and {
          cmdline = { view = "cmdline" },
          popupmenu = { enabled = false },
          presets = { command_palette = false },
          views = {
            cmdline = {
              -- Keep the command line inside the Neovim pane in Rex.
              relative = "win",
              position = { row = "10%", col = 0 },
              size = { width = "100%", height = 1 },
            },
            mini = {
              position = { row = -4, col = "96%" },
              -- Leave room for the native floating pane's header and insets.
              size = { min_height = 4, min_width = 64 },
            },
          },
        }
      or nil,
  },
}
