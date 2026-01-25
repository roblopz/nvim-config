---@class PrettyPath.PathProvider: PrettyPath.Provider
---@field super PrettyPath.Provider
local M = require('lualine-pretty-path.providers.base'):extend()

function M.can_handle(_)
  return true
end

function M:shorten_dir()
  if not self.opts.directories.shorten or #self.parts <= self.opts.directories.max_depth then
    return self.parts
  end

  local ellipsis = self.opts.symbols.ellipsis
  if #self.parts == 1 then
    return self.parts
  elseif #self.parts == 2 then
    return { self.parts[1], ellipsis }
  end

  local result = { self.parts[1], ellipsis }
  local remaining_slots = self.opts.directories.max_depth - 2 -- Account for first part and ellipsis

  -- Add the last N parts that fit in remaining slots
  local start_idx = #self.parts - remaining_slots + 1
  for i = start_idx, #self.parts do
    table.insert(result, self.parts[i])
  end

  return result
end

return M
