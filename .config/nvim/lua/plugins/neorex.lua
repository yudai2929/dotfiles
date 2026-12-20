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
              -- NUI applies position percentages to the space left after sizing.
              relative = "editor",
              anchor = "NW",
              position = { row = "10%", col = "91.67%" },
              -- Keep the prompt clear of the Rex header after Blink's menu closes.
              size = { width = "40%", height = 7 },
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
