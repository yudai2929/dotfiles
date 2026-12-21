local home = os.getenv("HOME")
local config_dir = (os.getenv("XDG_CONFIG_HOME") or (home .. "/.config")) .. "/rex"
local amber_path = home .. "/.local/share/rex/amber/amber.lua"
local load_amber, err = loadfile(amber_path)
if not load_amber then
  local exists = assert(rex.exec({ "test", "-e", amber_path }))
  if exists.code == 1 then
    rex.log("warn", "Amber is not installed at " .. amber_path .. "; NeoRex (Cmd+E) is unavailable. See README.md.")
    return
  end
  error(err)
end

local amber = load_amber()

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

rex.bind("cmd+e", "nvim")
