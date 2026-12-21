local terminal = "com.superlogical.terminal"
local config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")

rex.action({
  name = "hunk_review",
  title = "Open Hunk Review",
  run = function(ctx)
    local process = ctx.block_id and rex.block.call(terminal, "process", {})
    local cwd = process and process.foreground and process.foreground.cwd
    assert(cwd, "Open Hunk Review from a terminal pane with a working directory")

    local tab = assert(rex.session.new_window({
      window_label = "Hunk",
      layout = rex.layout.block({
        flavor = terminal .. ".shell",
        options = {
          cwd = cwd,
          interactive = true,
          command = { "env", "EDITOR=" .. config_home .. "/rex/hunk-editor/nvim", "hunk", "diff", "--watch" },
        },
      }),
    }))

    if ctx.client_id and (ctx.origin == "palette" or ctx.origin == "key") then
      rex.client.queue("session.select", { session_id = ctx.session_id, window_id = tab.window_id })
    end
    return tab
  end,
})
