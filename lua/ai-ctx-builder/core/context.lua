local M = {}

---@alias CursorLC { [1]: number, [2]: number }

---@class FileCtxSource
---@field path string
---@field start_cursor CursorLC?
---@field end_cursor CursorLC?

---@alias CtxStringType '"buffer"' | '"line"' | '"selection"'

---@param a CursorLC?
---@param b CursorLC?
local function compare_positions(a, b)
  if not a or not b then
    return 0
  end

  local line_a, col_a = a[1], a[2] or 0
  local line_b, col_b = b[1], b[2] or 0

  if line_a < line_b then
    return -1
  elseif line_a > line_b then
    return 1
  elseif col_a < col_b then
    return -1
  elseif col_a > col_b then
    return 1
  end

  return 0
end

---@param ctx_source FileCtxSource
---@return string
local function format_ctx_range(ctx_source)
  local rel_path = vim.fn.fnamemodify(ctx_source.path, ':.')
  local start_cursor = ctx_source.start_cursor

  if not start_cursor or not start_cursor[1] then
    return '@' .. rel_path
  end

  if start_cursor[1] == 1 then
    local col = start_cursor[2]
    if not col or col == 1 then
      return '@' .. rel_path
    end
  end

  local result = ('@%s:L%d'):format(rel_path, start_cursor[1])
  local end_cursor = ctx_source.end_cursor

  if end_cursor and end_cursor[1] and end_cursor[1] > start_cursor[1] then
    result = result .. '-L' .. end_cursor[1]
  end

  return result
end

---@param ctx_source FileCtxSource
---@return string
function M.get_buffer_ctx_string(ctx_source)
  return format_ctx_range { path = ctx_source.path }
end

---@param ctx_source FileCtxSource
---@return string
function M.get_line_ctx_string(ctx_source)
  local start_cursor = ctx_source.start_cursor

  if not start_cursor then
    return M.get_buffer_ctx_string(ctx_source)
  end

  return format_ctx_range {
    path = ctx_source.path,
    start_cursor = { start_cursor[1], start_cursor[2] },
  }
end

---@param ctx_source FileCtxSource
---@return string
function M.get_selection_ctx_string(ctx_source)
  local start_c = ctx_source.start_cursor and { ctx_source.start_cursor[1], ctx_source.start_cursor[2] }

  local end_c = ctx_source.end_cursor and { ctx_source.end_cursor[1], ctx_source.end_cursor[2] }

  if not start_c or not end_c then
    return M.get_line_ctx_string {
      path = ctx_source.path,
      start_cursor = start_c or end_c,
    }
  end

  if compare_positions(start_c, end_c) > 0 then
    start_c, end_c = end_c, start_c
  elseif compare_positions(start_c, end_c) == 0 then
    return M.get_line_ctx_string {
      path = ctx_source.path,
      start_cursor = start_c,
    }
  end

  return format_ctx_range {
    path = ctx_source.path,
    start_cursor = start_c,
    end_cursor = end_c,
  }
end

---@param ctx_source FileCtxSource
---@return string
function M.get_auto_ctx_string(ctx_source)
  ---@type CtxStringType
  local ctx_type = nil

  if ctx_source.start_cursor and ctx_source.end_cursor then
    ctx_type = 'selection'
  elseif ctx_source.start_cursor then
    ctx_type = 'line'
  else
    ctx_type = 'buffer'
  end

  if ctx_type == 'line' then
    return M.get_line_ctx_string(ctx_source)
  elseif ctx_type == 'selection' then
    return M.get_selection_ctx_string(ctx_source)
  else
    return M.get_buffer_ctx_string(ctx_source)
  end
end

---@class FileCtxSourceItem : FileCtxSource
---@field type CtxStringType?

---@param sources FileCtxSourceItem[]
---@param type CtxStringType?
---@return string[]
function M.get_file_list_ctx_string(sources, type)
  local results = {}

  for i, source in ipairs(sources or {}) do
    ---@type CtxStringType?
    local ctx_type = source.type or type

    if ctx_type == 'buffer' then
      results[i] = M.get_buffer_ctx_string(source)
    elseif ctx_type == 'line' then
      results[i] = M.get_line_ctx_string(source)
    elseif ctx_type == 'selection' then
      results[i] = M.get_selection_ctx_string(source)
    else
      results[i] = M.get_auto_ctx_string(source)
    end
  end

  return results
end

return M
