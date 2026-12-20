return {
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = vim.g.neorex and "neorex" or nil },
  },
  {
    "folke/noice.nvim",
    opts = vim.g.neorex
        and {
          views = {
            cmdline_popup = {
              position = { row = "82%", col = 2 },
              size = { min_width = 24, width = "auto", height = 1 },
            },
            cmdline_popupmenu = {
              position = { row = "65%", col = 2 },
              size = { min_width = 24, width = "auto", max_height = 10 },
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
