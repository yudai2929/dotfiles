local home = os.getenv("HOME")
local config_dir = (os.getenv("XDG_CONFIG_HOME") or (home .. "/.config")) .. "/rex"
local amber = dofile(home .. "/.local/share/rex/amber/amber.lua")

amber.setup({
  plugins = {
    {
      "nwiizo/rex-nvim",
      main = "rex-nvim",
      opts = {
        command = {
          "sh",
          "-c",
          'export PATH="$HOME/.local/bin:$PATH"; exec "$@"',
          "rex-nvim",
          "mise",
          "exec",
          "aqua:neovim/neovim",
          "--",
          home .. "/.local/bin/neorex",
        },
      },
      build = function(ctx)
        return ctx.exec({
          "sh",
          "-c",
          'mkdir -p rex && cp "$1" rex/rex-nvim.lua',
          "amber-rex-nvim",
          config_dir .. "/adapters/rex-nvim.lua",
        })
      end,
    },
  },
})
