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

-- Disable default LazyVim buffer mappings
pcall(vim.keymap.del, "n", "<S-h>")
pcall(vim.keymap.del, "n", "<S-l>")
pcall(vim.keymap.del, "n", "[b")
pcall(vim.keymap.del, "n", "]b")
pcall(vim.keymap.del, "n", "<leader>bb")
pcall(vim.keymap.del, "n", "<leader>`")
pcall(vim.keymap.del, "n", "<leader>bd")
pcall(vim.keymap.del, "n", "<leader>bo")
pcall(vim.keymap.del, "n", "<leader>bD")

-- Disable selected default LazyVim utility mappings
pcall(vim.keymap.del, "n", "<leader>ur")
pcall(vim.keymap.del, "n", "<leader>K")
pcall(vim.keymap.del, "n", "<leader>l")
pcall(vim.keymap.del, "n", "<leader>fn")
pcall(vim.keymap.del, "n", "<leader>xl")
pcall(vim.keymap.del, "n", "<leader>xq")
pcall(vim.keymap.del, "n", "<leader>cf")
pcall(vim.keymap.del, "x", "<leader>cf")
pcall(vim.keymap.del, "n", "[w")
pcall(vim.keymap.del, "n", "]w")
pcall(vim.keymap.del, "n", "<leader>cd")
pcall(vim.keymap.del, "n", "<leader>ui")
pcall(vim.keymap.del, "n", "<leader>uI")
pcall(vim.keymap.del, "n", "<leader>L")
pcall(vim.keymap.del, "n", "<leader><tab>l")
pcall(vim.keymap.del, "n", "<leader><tab>o")
pcall(vim.keymap.del, "n", "<leader><tab>f")
pcall(vim.keymap.del, "n", "<leader><tab><tab>")
pcall(vim.keymap.del, "n", "<leader><tab>]")
pcall(vim.keymap.del, "n", "<leader><tab>d")
pcall(vim.keymap.del, "n", "<leader><tab>[")
pcall(vim.keymap.del, "n", "<localleader>r")
pcall(vim.keymap.del, "x", "<localleader>r")

-- Disable LazyVim/LazyVim+Snacks toggle mappings
pcall(vim.keymap.del, "n", "<leader>uf")
pcall(vim.keymap.del, "n", "<leader>uF")
pcall(vim.keymap.del, "n", "<leader>us")
pcall(vim.keymap.del, "n", "<leader>uw")
pcall(vim.keymap.del, "n", "<leader>uL")
pcall(vim.keymap.del, "n", "<leader>ud")
pcall(vim.keymap.del, "n", "<leader>ul")
pcall(vim.keymap.del, "n", "<leader>uc")
pcall(vim.keymap.del, "n", "<leader>uA")
pcall(vim.keymap.del, "n", "<leader>uT")
pcall(vim.keymap.del, "n", "<leader>ub")
pcall(vim.keymap.del, "n", "<leader>uD")
pcall(vim.keymap.del, "n", "<leader>ua")
pcall(vim.keymap.del, "n", "<leader>ug")
pcall(vim.keymap.del, "n", "<leader>uS")
pcall(vim.keymap.del, "n", "<leader>uh")
pcall(vim.keymap.del, "n", "<leader>dpp")
pcall(vim.keymap.del, "n", "<leader>dph")
pcall(vim.keymap.del, "n", "<leader>wm")
pcall(vim.keymap.del, "n", "<leader>uZ")
pcall(vim.keymap.del, "n", "<leader>uz")

-- Disable default LazyVim Snacks mappings (to re-add selectively later)
pcall(vim.keymap.del, "n", "<leader>gg")
pcall(vim.keymap.del, "n", "<leader>gG")
pcall(vim.keymap.del, "n", "<leader>gL")
pcall(vim.keymap.del, "n", "<leader>gb")
pcall(vim.keymap.del, "n", "<leader>gf")
pcall(vim.keymap.del, "n", "<leader>gl")
pcall(vim.keymap.del, "n", "<leader>gB")
pcall(vim.keymap.del, "x", "<leader>gB")
pcall(vim.keymap.del, "n", "<leader>gY")
pcall(vim.keymap.del, "x", "<leader>gY")
pcall(vim.keymap.del, "n", "<leader>fT")
pcall(vim.keymap.del, "n", "<leader>ft")
pcall(vim.keymap.del, "n", "<C-/>")
pcall(vim.keymap.del, "t", "<C-/>")
pcall(vim.keymap.del, "n", "<C-_>")
pcall(vim.keymap.del, "t", "<C-_>")

pcall(vim.keymap.del, "i", "<C-s>")
pcall(vim.keymap.del, "x", "<C-s>")
pcall(vim.keymap.del, "n", "<C-s>")
pcall(vim.keymap.del, "s", "<C-s>")

-- Window navigation (from old config)
vim.keymap.set("n", "<M-S-Right>", "<C-w>l", { desc = "Move to right window", remap = true })
vim.keymap.set("n", "<M-S-Left>", "<C-w>h", { desc = "Move to left window", remap = true })
vim.keymap.set("n", "<M-S-Up>", "<C-w>k", { desc = "Move to window above", remap = true })
vim.keymap.set("n", "<M-S-Down>", "<C-w>j", { desc = "Move to window below", remap = true })

-- Window and tab actions (from old config)
vim.keymap.set("n", "<C-c>", "<Cmd>close<CR>", { desc = "Close window" })
vim.keymap.set("n", "<C-w>tt", "<Cmd>tabnew<CR>", { desc = "New tab" })
vim.keymap.set("n", "<C-w>tc", "<Cmd>tabclose<CR>", { desc = "Close tab" })

-- Hold-friendly window resizing (Option+Shift+h/j/k/l)
vim.keymap.set("n", "<M-H>", "<Cmd>vertical resize -2<CR>", { desc = "Resize window narrower" })
vim.keymap.set("n", "<M-L>", "<Cmd>vertical resize +2<CR>", { desc = "Resize window wider" })
vim.keymap.set("n", "<M-J>", "<Cmd>resize +2<CR>", { desc = "Resize window taller" })
vim.keymap.set("n", "<M-K>", "<Cmd>resize -2<CR>", { desc = "Resize window shorter" })

-- Word navigation with Option/Alt (like terminal apps)
vim.keymap.set({ "n", "x", "o" }, "<M-Right>", "w", { desc = "Word forward" })
vim.keymap.set({ "n", "x", "o" }, "<M-f>", "w", { desc = "Word forward" })
vim.keymap.set({ "n", "x", "o" }, "<M-Left>", "b", { desc = "Word back" })
vim.keymap.set({ "n", "x", "o" }, "<M-b>", "b", { desc = "Word back" })
vim.keymap.set("i", "<M-Right>", "<C-o>w", { desc = "Word forward (insert)" })
vim.keymap.set("i", "<M-f>", "<C-o>w", { desc = "Word forward (insert)" })
vim.keymap.set("i", "<M-Left>", "<C-o>b", { desc = "Word back (insert)" })
vim.keymap.set("i", "<M-b>", "<C-o>b", { desc = "Word back (insert)" })

-- New line without entering insert mode
vim.keymap.set("n", "<leader>o", function()
  return "o<Esc>"
end, { desc = "New line below - no insert", expr = true })

vim.keymap.set("n", "<leader>O", function()
  return "O<Esc>"
end, { desc = "New line above - no insert", expr = true })

-- Enter visual-line selection with Shift+Up/Down
vim.keymap.set("n", "<S-Up>", "<S-v><Up>", { desc = "Enter visual line mode up" })
vim.keymap.set("n", "<S-Down>", "<S-v><Down>", { desc = "Enter visual line mode down" })

-- Indent / outdent by one shiftwidth (tab step)
vim.keymap.set("n", "<A-l>", ">>", { desc = "Indent line" })
vim.keymap.set("n", "<A-h>", "<<", { desc = "Outdent line" })
vim.keymap.set("i", "<A-l>", "<Esc>>>gi", { desc = "Indent line" })
vim.keymap.set("i", "<A-h>", "<Esc><<gi", { desc = "Outdent line" })
vim.keymap.set("v", "<A-l>", ">gv", { desc = "Indent selection" })
vim.keymap.set("v", "<A-h>", "<gv", { desc = "Outdent selection" })

-- Keep cursor in place when searching current word with *
vim.keymap.set("n", "*", function()
  local word = vim.fn.expand("<cword>")
  vim.fn.setreg("/", "\\<" .. word .. "\\>")
  vim.opt.hlsearch = true
end, { desc = "Highlight word under cursor (stay)" })

-- Dismiss notifications/popups (Noice + Snacks)
vim.keymap.set("n", ",.", function()
  local ok_noice, noice = pcall(require, "noice")
  if ok_noice then
    pcall(noice.cmd, "dismiss")
  end

  local ok_snacks, snacks = pcall(require, "snacks")
  if ok_snacks and snacks.notifier then
    pcall(snacks.notifier.hide)
  end
end, { desc = "Dismiss notifications" })

-- Yank file paths (from old config, improved for unnamed buffers)
local function yank_to_active_register(value, title)
  local reg = vim.v.register
  if reg == "" then
    reg = '"'
  end
  local regtype = vim.fn.getregtype(reg)
  vim.fn.setreg(reg, value, regtype)
  vim.notify(value, vim.log.levels.INFO, { title = title or ("Yanked (" .. reg .. ")") })
end

vim.keymap.set("n", "<leader>yf", function()
  local rel = vim.fn.fnamemodify(vim.fn.expand("%"), ":.")
  yank_to_active_register(rel ~= "" and rel or "[No Name]", "Yank file path (relative)")
end, { desc = "Yank file path (relative to cwd)" })

vim.keymap.set("n", "<leader>yF", function()
  local abs = vim.fn.expand("%:p")
  yank_to_active_register(abs ~= "" and abs or "[No Name]", "Yank full file path")
end, { desc = "Yank full file path" })

-- Ghostty "special" save mappings
vim.keymap.set({ "n", "i" }, "ã-Xss", "<cmd>w<CR>", { desc = "Save file" })
vim.keymap.set({ "n", "i" }, "ã-Xsa", "<cmd>wa<CR>", { desc = "Save all files" })

-- Name custom prefixes so which-key doesn't show "+N mappings"
local ok_wk, wk = pcall(require, "which-key")
if ok_wk then
  wk.add({
    { "gd", group = "LSP Goto" },
    { "gdd", group = "Definition" },
    { "gdi", group = "Implementation" },
    { "gdt", group = "Type Definition" },
    { "gdD", group = "Declaration" },
    { "gr", group = "References / Calls" },
    { "<leader>fp", group = "Picker" },
    { "<leader>y", group = "Yank" },
  }, { mode = "n" })
end
