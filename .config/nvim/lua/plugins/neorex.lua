return {
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = vim.g.neorex and "neorex" or nil },
  },
  {
    "saghen/blink.cmp",
    -- Use Neovim's command completion so hiding Blink's menu cannot shrink the Rex float.
    opts = vim.g.neorex and { cmdline = { enabled = false } } or nil,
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
              -- Inset the Rex float from the edges of the right Neovim pane.
              relative = "editor",
              anchor = "NE",
              position = { row = "10%", col = "194%" },
              -- Leave room for the Rex header with a single command grid.
              size = { width = "40%", height = 5 },
              border = { style = "none", padding = { 0, 0 } },
              scrollbar = false,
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
