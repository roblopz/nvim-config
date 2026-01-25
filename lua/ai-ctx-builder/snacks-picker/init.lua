local context = require 'ai-ctx-builder.core.context'
local util = require 'ai-ctx-builder.core.util'
local ui = require 'ai-ctx-builder.ui'

local M = {}

---@module 'snacks'

---@param picker snacks.Picker
---@return FileCtxSource?, snacks.picker.Item?
local function get_picker_ctx_source(picker)
  local items = picker:selected { fallback = true }
  if not items or not items[1] then
    util.notify('No valid entry selected', vim.log.levels.WARN)
    return nil, nil
  end

  local item = items[1]
  local file = item.file or item._path
  if not file or file == '' then
    util.notify('Selected entry has no file path', vim.log.levels.WARN)
    return nil, nil
  end

  ---@type FileCtxSource
  local res = {
    path = file,
    start_cursor = item.pos,
    end_cursor = nil,
  }

  return res, item
end

---@param picker snacks.Picker
---@param _ snacks.picker.Item?
---@param _ snacks.picker.Action?
function M.ctx_string_put(picker, _, _)
  local ctx_src = get_picker_ctx_source(picker)
  if not ctx_src then
    return
  end

  local ctx_string = context.get_auto_ctx_string(ctx_src)
  picker:close()
  util.put_text(ctx_string)
end

---@param picker snacks.Picker
---@param _ snacks.picker.Item?
---@param _ snacks.picker.Action?
function M.ctx_string_pick_put(picker, _, _)
  local ctx_src = get_picker_ctx_source(picker)
  if not ctx_src then
    return
  end

  ---@type boolean
  local started_insert_mode = vim.fn.mode():find 'i'

  ui.float_pick_ctx(ctx_src, function(res_ctx_src)
    -- Not chosen
    if not res_ctx_src then
      if not picker.closed then
        picker:focus()
        if started_insert_mode then
          vim.cmd 'startinsert'
        end
      end

      return
    end

    if not picker.closed then
      picker:close()
    end

    util.put_text(context.get_auto_ctx_string(res_ctx_src))
  end)
end

return M
