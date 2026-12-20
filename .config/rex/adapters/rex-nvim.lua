return {
  setup = function(opts, ctx)
    local load_nvim = assert(loadfile(ctx.dir .. "/nvim.lua"))
    load_nvim(opts.command)
  end,
}
