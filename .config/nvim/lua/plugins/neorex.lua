return {
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = vim.g.neorex and "neorex" or nil },
  },
  {
    "saghen/blink.cmp",
    opts = vim.g.neorex
        and {
          completion = {
            -- Blink's shared menu renderer uses these settings in command mode too.
            menu = {
              max_height = 4,
              scrollbar = false,
              draw = { align_to = "none", padding = 0 },
            },
          },
        }
      or nil,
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
              position = { row = "10%", col = "98.08%" },
              -- Keep the prompt clear of the Rex header after Blink's menu closes.
              size = { width = "48%", height = 10 },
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
