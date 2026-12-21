vim.keymap.set("n", "<C-p>", LazyVim.pick("files", { layout = { preset = "default" } }), { desc = "Quick Open" })
vim.keymap.set("n", "<F1>", function()
  Snacks.picker.commands({ layout = { preset = "vscode" } })
end, { desc = "Command Palette" })

vim.keymap.set({ "n", "i", "x" }, "<D-z>", "<Cmd>undo<CR>", { desc = "Undo" })
vim.keymap.set({ "n", "i", "x" }, "<D-S-z>", "<Cmd>redo<CR>", { desc = "Redo" })
vim.keymap.set({ "n", "i", "x" }, "<D-s>", "<Cmd>update<CR>", { desc = "Save File" })
vim.keymap.set("x", "<D-c>", '"+y', { desc = "Copy Selection to Clipboard" })
