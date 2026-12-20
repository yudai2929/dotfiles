return {
  {
    "folke/snacks.nvim",
    init = function()
      vim.keymap.set("n", "<LeftMouse>", function()
        local mouse = vim.fn.getmousepos()
        for _, picker in ipairs(Snacks.picker.get({ source = "explorer" })) do
          if mouse.winid == picker.list.win.win then
            return "<LeftMouse><Plug>(dotfiles-explorer-click)"
          end
        end
        return "<LeftMouse>"
      end, { expr = true })
    end,
    opts = {
      picker = {
        sources = {
          explorer = {
            hidden = true,
            actions = {
              explorer_click = function(picker)
                local mouse = vim.fn.getmousepos()
                if mouse.winid ~= picker.list.win.win or mouse.line == 0 then
                  return
                end

                local index = picker.list:row2idx(mouse.line)
                if picker.list:get(index) then
                  picker.list:move(index, true)
                  picker:action("confirm")
                end
              end,
            },
            win = {
              list = {
                keys = {
                  ["<Plug>(dotfiles-explorer-click)"] = "explorer_click",
                  ["<2-LeftMouse>"] = false,
                },
              },
            },
          },
          files = { hidden = true },
        },
      },
    },
  },
}
