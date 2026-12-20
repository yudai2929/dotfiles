rex.unbind("cmd+d", "pane.split.right")
rex.unbind("shift+cmd+d", "pane.split.down")
rex.bind("cmd+\\", "pane.split.right")
rex.bind("shift+cmd+\\", "pane.split.down")

local function find_tab(ctx)
  local session = ctx.session_id and rex.session.view({})
  if not session then
    return
  end

  local window_id = session.active_window_id
  if ctx.block_id then
    local pane = rex.session.describe_block({ block_id = ctx.block_id })
    window_id = pane and pane.block and pane.block.window_id
  end

  for _, tab in ipairs(session.windows or {}) do
    if tab.window_id == window_id then
      return tab
    end
  end
end

rex.action({
  name = "confirm_close_tab",
  title = "Close Tab with Confirmation…",
  args = { type = "object", properties = { pane_first = { type = "boolean" } } },
  run = function(ctx, args)
    local tab = find_tab(ctx)
    if not tab then
      return
    end

    if args.pane_first then
      local pane_count = 0
      for _, layer in ipairs(tab.layers or {}) do
        pane_count = pane_count + #(layer.blocks or {})
        if pane_count > 1 then
          rex.client.queue("client.close")
          return
        end
      end
    end

    local choice = rex.ui.pick({
      title = "Close tab “" .. (tab.label or "Untitled") .. "”?",
      items = {
        { id = "close", title = "Close Tab" },
        { id = "cancel", title = "Cancel" },
      },
    })
    if choice == "close" then
      return rex.session.close_window({ window_id = tab.window_id, undoable = true })
    end
  end,
})

rex.bind("alt+cmd+w", "confirm_close_tab")
rex.bind("cmd+w", "confirm_close_tab", { pane_first = true })
