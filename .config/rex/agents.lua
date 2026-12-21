rex.action({
  name = "new_agent_tab",
  title = "New Agent Tab…",
  run = function(ctx)
    local terminal = "com.superlogical.terminal"
    local process = ctx.block_id and rex.block.call(terminal, "process", {})
    local cwd = process and process.foreground and process.foreground.cwd

    local command, reason = rex.ui.pick({
      title = "Open Agent in New Tab",
      items = {
        { id = "codex", title = "Codex" },
        { id = "claude", title = "Claude Code" },
      },
    })
    if reason == "cancelled" then
      return
    end
    assert(command, reason)

    local tab = assert(rex.session.new_window({
      window_label = command == "codex" and "Codex" or "Claude Code",
      layout = rex.layout.block({
        flavor = terminal .. ".shell",
        options = {
          cwd = cwd,
          interactive = true,
          command = { command },
        },
      }),
    }))

    if ctx.client_id then
      rex.client.queue("session.select", {
        session_id = ctx.session_id,
        window_id = tab.window_id,
      })
    end
    return tab
  end,
})

rex.bind("ctrl+cmd+t", "new_agent_tab")
