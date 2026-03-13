-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua

-- Disable selected LazyVim default autocmd groups
pcall(vim.api.nvim_del_augroup_by_name, "lazyvim_checktime")
pcall(vim.api.nvim_del_augroup_by_name, "lazyvim_highlight_yank")

-- Prefix for all user-defined autocmd groups
local function user_augroup(name)
  return vim.api.nvim_create_augroup("config_" .. name, { clear = true })
end

-- Merged checktime behavior (old config + LazyVim defaults)
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI", "TermClose", "TermLeave" }, {
  group = user_augroup("checktime"),
  callback = function()
    if vim.o.buftype ~= "nofile" and vim.fn.mode() ~= "c" then
      vim.cmd("checktime")
    end
  end,
})
