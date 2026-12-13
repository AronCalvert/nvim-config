-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Back to the start screen (logo + date + menu).
vim.keymap.set("n", "<leader>h", function() Snacks.dashboard() end, { desc = "Home (dashboard)" })

-- Minutes, book notes and articles (<leader>n…), see lua/config/notes.lua.
require("config.notes")
