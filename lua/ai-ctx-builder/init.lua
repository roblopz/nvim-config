local M = {}

local main = require('ai-ctx-builder.main')
local util = require('ai-ctx-builder.core.util')

local g = {
  registers = {'"', '*'}
};

M.quick_fix_ctx = main.quick_fix_ctx

---@param notify? boolean default: true
function M.yank_buffer_ctx(notify)
  local ctx = main.buffer_ctx()
  if not ctx then
    util.notify('ai-ctx-builder: No buffer context available', vim.log.levels.WARN)
    return
  end

  util.set_regs(ctx, g.registers, notify)
end

return M
