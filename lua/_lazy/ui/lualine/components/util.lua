---@class HighlightGroup
---@field key string
---@field group string
---@field config vim.api.keyset.highlight

local M = {}

---@param text string
---@param h_group string
---@return string
function M.hi_text(text, h_group)
  return '%#' .. h_group .. '#' .. text
end

function M.is_neo_tree_preview()
  return vim.w['neo_tree_preview'] == 1
end

function M.is_neo_tree()
  return M.is_neo_tree_preview() or vim.bo.filetype == 'neo-tree'
end

---@param buf? number
---@return boolean
function M.is_scratch_buffer(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  local bufname = vim.api.nvim_buf_get_name(buf)
  local sctach_path = vim.fn.stdpath 'data' .. '/scratch'
  return string.sub(bufname, 1, #sctach_path) == sctach_path
end

---@param buf number
function M.get_scratch_name(buf)
  ---@type snacks.scratch.File
  local found

  local fname = vim.api.nvim_buf_get_name(buf)
  local scratchs = Snacks.scratch.list()

  for _, s in pairs(scratchs) do
    if s.file == fname then
      found = s
      break
    end
  end

  if not found then
    return '<Scratch>'
  end

  return string.format('<Scratch> %s (%s)', found.name, vim.fn.fnamemodify(found.cwd, ':t'))
end

return M
