-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua

-- Disable selected LazyVim default autocmd groups
pcall(vim.api.nvim_del_augroup_by_name, "lazyvim_checktime")
pcall(vim.api.nvim_del_augroup_by_name, "lazyvim_highlight_yank")
pcall(vim.api.nvim_del_augroup_by_name, "lazyvim_wrap_spell")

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

-- Show inlay hints only in normal mode (hide in insert/visual and others)
local function update_inlay_hints_visibility(bufnr)
  if not vim.lsp.inlay_hint then
    return
  end

  local mode = vim.api.nvim_get_mode().mode
  local show = mode:sub(1, 1) == "n"
  vim.lsp.inlay_hint.enable(show, { bufnr = bufnr or 0 })
end

vim.api.nvim_create_autocmd({ "ModeChanged", "LspAttach", "BufEnter" }, {
  group = user_augroup("inlay_hints_normal_mode_only"),
  callback = function(args)
    update_inlay_hints_visibility(args.buf)
  end,
})
