local M = {}

local inited = false

local function init()
  if not inited then
    inited = true
  end
end

---@return string
function M.tabs_render()
  init()

  local tab_count = vim.fn.tabpagenr '$'
  if tab_count <= 1 then
    return ''
  end

  local curr_tab = vim.fn.tabpagenr()
  return 'Tab ' .. curr_tab
end

function M.dynamic_render()
  init()

  local search_count = require 'lualine.components.searchcount' {}
  local selection_count = require 'lualine.components.selectioncount'
  local progress = require 'lualine.components.progress'

  local mode = vim.fn.mode(true)
  local rec = vim.fn.reg_recording()

  if rec ~= '' then
    return 'Rec @ ' .. rec
  elseif vim.v.hlsearch > 0 then
    return search_count:update_status()
  elseif mode:match 'V' or mode:match 'v' then
    local line_start = vim.fn.line 'v'
    local line_end = vim.fn.line '.'
    local sel_count = selection_count()
    local suffix = ''

    if mode:match 'V' or line_start ~= line_end then
      suffix = ' lines'
    else
      suffix = ' chars'
    end

    return sel_count .. suffix
  end

  return progress()
end

return M
