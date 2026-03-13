local context = require 'ai-ctx-builder.core.context'

local M = {}

---@alias QuickFixCtxFormat 'comma_sep' | 'space_sep' | 'list' | 'raw' | fun(ctx_strings: string[]): string

---@class QuickFixCtxOptions
---@field format QuickFixCtxFormat?
---@field include_position boolean?

---@param options QuickFixCtxOptions?
---@return string|string[]
function M.quick_fix_ctx(options)
  options = options or {}

  ---@type QuickFixCtxFormat?
  local format = options.format
  local include_position = options.include_position == nil and true or options.include_position

  ---@type table
  local qf_items = vim.fn.getqflist()
  if type(qf_items) ~= 'table' then
    vim.notify('ai-ctx-builder.quick_fix_ctx: failed to read quickfix list', vim.log.levels.WARN)
    if format == 'raw' then
      return {}
    end

    return ''
  end

  ---@type FileCtxSourceItem[]
  local sources = {}

  for _, qf_item in ipairs(qf_items) do
    local path = qf_item.filename
    if (not path or path == '') and qf_item.bufnr and qf_item.bufnr > 0 then
      path = vim.api.nvim_buf_get_name(qf_item.bufnr)
    end

    if path and path ~= '' then
      ---@type FileCtxSourceItem
      local source = { path = path }

      if include_position then
        local start_line = tonumber(qf_item.lnum)
        local start_col = tonumber(qf_item.col)
        if start_line and start_line > 0 then
          source.start_cursor = { start_line, start_col and math.max(start_col, 0) or 0 }

          local end_line = tonumber(qf_item.end_lnum)
          local end_col = tonumber(qf_item.end_col)
          if end_line and end_line > 0 then
            source.end_cursor = { end_line, end_col and math.max(end_col, 0) or 0 }
          end
        end
      end

      table.insert(sources, source)
    end
  end

  if vim.tbl_isempty(sources) then
    vim.notify('ai-ctx-builder.quick_fix_ctx: quickfix list has no file entries', vim.log.levels.WARN)
    if format == 'raw' then
      return {}
    end

    return ''
  end

  ---@type string[]
  local ctx_strings = context.get_file_list_ctx_string(sources)

  if type(format) == 'function' then
    return format(ctx_strings)
  end

  if format == 'raw' then
    return ctx_strings
  elseif format == 'space_sep' then
    return table.concat(ctx_strings, ' ')
  elseif format == 'list' then
    return '- ' .. table.concat(ctx_strings, '\n- ')
  end

  -- default and comma_sep
  return table.concat(ctx_strings, ', ')
end

---@return string | nil
function M.buffer_ctx()
  local path = vim.api.nvim_buf_get_name(0)

  if not path or path == '' then
    return nil
  end

  return context.get_buffer_ctx_string({ path = path })
end

return M
