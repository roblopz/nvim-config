-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Disable default LazyVim window navigation / resize mappings
pcall(vim.keymap.del, "n", "<C-h>")
pcall(vim.keymap.del, "n", "<C-j>")
pcall(vim.keymap.del, "n", "<C-k>")
pcall(vim.keymap.del, "n", "<C-l>")
pcall(vim.keymap.del, "n", "<C-Up>")
pcall(vim.keymap.del, "n", "<C-Down>")
pcall(vim.keymap.del, "n", "<C-Left>")
pcall(vim.keymap.del, "n", "<C-Right>")

-- Window navigation (from old config)
vim.keymap.set("n", "<M-S-Right>", "<C-w>l", { desc = "Move to right window", remap = true })
vim.keymap.set("n", "<M-S-Left>", "<C-w>h", { desc = "Move to left window", remap = true })
vim.keymap.set("n", "<M-S-Up>", "<C-w>k", { desc = "Move to window above", remap = true })
vim.keymap.set("n", "<M-S-Down>", "<C-w>j", { desc = "Move to window below", remap = true })

-- Ghostty "special" save mappings
vim.keymap.set({ "n", "i" }, "ã-Xss", "<cmd>w<CR>", { desc = "Save file" })
vim.keymap.set({ "n", "i" }, "ã-Xsa", "<cmd>wa<CR>", { desc = "Save all files" })
