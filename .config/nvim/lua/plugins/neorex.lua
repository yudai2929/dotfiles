return {
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = vim.g.neorex and "neorex" or nil },
  },
  {
    "folke/noice.nvim",
    opts = vim.g.neorex
        and {
          cmdline = { view = "cmdline_popup" },
          popupmenu = { enabled = false },
          presets = { command_palette = false },
          views = {
            cmdline_popup = {
              -- Put the command line in a Rex float over the right Neovim pane.
              relative = "editor",
              anchor = "NE",
              position = { row = "10%", col = "200%" },
              size = { width = "50%", height = 3 },
              border = { style = "none", padding = { 1, 1 } },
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
