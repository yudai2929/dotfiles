rex.bind("cmd+e", "nvim")

local terminal = "com.superlogical.terminal"

local function send_nvim_shortcut(ctx, key, shift)
  local process = ctx.block_id and rex.block.call(terminal, "process", {})
  local foreground = process and process.foreground
  if not foreground or (foreground.name ~= "nvim" and foreground.name ~= "neorex") then
    return false
  end

  -- The Mac client's Send Key drops Command-letter chords. Write their CSI u form to Neovim.
  local modifiers = shift and 10 or 9
  local sequence = string.format("\027[%d;%du", key:byte(), modifiers)
  return rex.block.call(terminal, "write", { data = sequence }) ~= nil
end

rex.action({
  name = "nvim_edit_shortcut",
  title = "Send Neovim Editing Shortcut",
  args = {
    type = "object",
    properties = {
      key = { enum = { "s", "z" } },
      shift = { type = "boolean" },
    },
    required = { "key" },
  },
  run = function(ctx, args)
    send_nvim_shortcut(ctx, args.key, args.shift)
  end,
})

rex.bind("cmd+c", function(ctx)
  return send_nvim_shortcut(ctx, "c")
end)
rex.bind("cmd+s", "nvim_edit_shortcut", { key = "s" })
rex.bind("cmd+z", "nvim_edit_shortcut", { key = "z" })
rex.bind("shift+cmd+z", "nvim_edit_shortcut", { key = "z", shift = true })
