local M = {}

---@type snacks.win.Config|{}
M.styles = {
  relative = 'cursor',
  keys = {
    i_esc = { '<esc>', { 'cmp_close', 'cancel' }, mode = 'i', expr = true },
    close = { '<C-c>', { 'cmp_close', 'cancel' }, mode = { 'i', 'n' }, expr = true },
    i_ctrl_w = { '<c-w>', '<c-s-w>', mode = 'i', expr = true },
  },
}

return M
