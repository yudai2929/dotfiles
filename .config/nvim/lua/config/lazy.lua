vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.lazyvim_picker = "snacks"

-- The Homebrew Tree-sitter CLI may precede mise on the terminal's PATH.
local tree_sitter = vim.system({ "mise", "which", "tree-sitter" }, { text = true }):wait()
if tree_sitter.code == 0 then
  vim.env.PATH = vim.fs.dirname(vim.trim(tree_sitter.stdout)) .. ":" .. vim.env.PATH
end

local lazypath = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy", "lazy.nvim")
if not vim.uv.fs_stat(lazypath) then
  local result = vim
    .system({
      "git",
      "clone",
      "--filter=blob:none",
      "--branch=stable",
      "https://github.com/folke/lazy.nvim.git",
      lazypath,
    }, { text = true })
    :wait()
  if result.code ~= 0 then
    error("Could not install lazy.nvim:\n" .. (result.stderr or ""))
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    { import = "plugins" },
  },
  install = { colorscheme = { "tokyonight", "habamax" } },
  performance = { rtp = { paths = { vim.g.neorex_runtime } } },
})
