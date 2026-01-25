local util = require '_lazy.ui.lualine.components.util'

local M = {}

---@type string[]
local colors = {
  text = '#cad3f5',
  text_dimmed = '#b5bfe2',
  text_blue = '#8caaee',
  text_dark = '#232634',
  text_dark_ligher = '#414559',
  text_success = '#A6DA95',
  lualine_section_bg = '#363A4F',
  lualine_section_bg_inactive = '#2E3240',
  neovim_preview_bg = '#87A9EE',
}

---@type table<string, HighlightGroup>
local hi = {
  file = {
    key = 'file',
    group = 'WinbarFileActive',
    config = { fg = colors.text_blue, bg = colors.lualine_section_bg },
  },
  neo_tree_preview = {
    key = 'neo_tree_preview',
    group = 'WinbarNeoTreePreview',
    config = { fg = colors.text_dark, bg = colors.neovim_preview_bg },
  },
  neo_tree_preview_file = {
    key = 'neo_tree_preview_file',
    group = 'WinbarNeoTreePreviewFile',
    config = { fg = colors.text_dark_ligher },
  },
  harpoon_icon = {
    key = 'harpoon_icon',
    group = 'WinbarHarpoonIcon',
    config = { fg = '#61afef', bg = colors.lualine_section_bg },
  },
  harpoon_inactive = {
    key = 'harpoon_inactive',
    group = 'WinbarHarpoonInactive',
    config = { fg = '#8b9798', bg = colors.lualine_section_bg },
  },
  harpoon_active = {
    key = 'harpoon_active',
    group = 'WinbarHarpoonActive',
    config = { fg = colors.text_success, bg = colors.lualine_section_bg },
  },
  text_white = {
    key = 'text_white',
    group = 'WinbarTextWhite',
    config = { fg = '#cad3f5', bg = colors.lualine_section_bg },
  },
  diagnostic_ok = {
    key = 'diagnostic_ok',
    group = 'WinbarDiagnostic_ok',
    config = { fg = colors.text_success, bg = colors.lualine_section_bg },
  },
  diagnostic_error = {
    key = 'diagnostic_error',
    group = 'WinbarDiagnostic_error',
    config = { fg = '#ED8796', bg = colors.lualine_section_bg },
  },
  diagnostic_warn = {
    key = 'diagnostic_warn',
    group = 'WinbarDiagnostic_warn',
    config = { fg = '#EED49F', bg = colors.lualine_section_bg },
  },
  diagnostic_info = {
    key = 'diagnostic_info',
    group = 'WinbarDiagnostic_info',
    config = { fg = '#91D7E3', bg = colors.lualine_section_bg },
  },
  diagnostic_hint = {
    key = 'diagnostic_hint',
    group = 'WinbarDiagnostic_hint',
    config = { fg = '#8BD5CA', bg = colors.lualine_section_bg },
  },
  lualine_bg = {
    key = 'lualine_bg',
    group = 'WinbarLualineBg',
    config = { fg = colors.lualine_section_bg, bg = 'none' },
  },
  buf_modified = {
    key = 'buf_modified',
    group = 'WinbarBufModified',
    config = { fg = '#f5a97f', bg = colors.lualine_section_bg },
  },
}

---@type table<string, HighlightGroup>
local hi_inactive = {
  file = {
    key = 'file',
    group = 'WinbarFileInactive_Inactive',
    config = { fg = colors.text_dimmed, bg = colors.lualine_section_bg_inactive },
  },
  harpoon_icon = {
    key = 'harpoon_icon',
    group = 'WinbarHarpoonIcon_Inactive',
    config = { fg = '#61afef', bg = colors.lualine_section_bg_inactive },
  },
  harpoon_inactive = {
    key = 'harpoon_inactive',
    group = 'WinbarHarpoonInactive_Inactive',
    config = { fg = '#8b9798', bg = colors.lualine_section_bg_inactive },
  },
  harpoon_active = {
    key = 'harpoon_active',
    group = 'WinbarHarpoonActive_Inactive',
    config = { fg = colors.text_success, bg = colors.lualine_section_bg_inactive },
  },
  text_white = {
    key = 'text_white',
    group = 'WinbarTextWhite_Inactive',
    config = { fg = '#cad3f5', bg = colors.lualine_section_bg_inactive },
  },
  diagnostic_ok = {
    key = 'diagnostic_ok',
    group = 'WinbarDiagnostic_ok_Inactive',
    config = { fg = colors.text_success, bg = colors.lualine_section_bg_inactive },
  },
  diagnostic_error = {
    key = 'diagnostic_error',
    group = 'WinbarDiagnostic_error_Inactive',
    config = { fg = '#ED8796', bg = colors.lualine_section_bg_inactive },
  },
  diagnostic_warn = {
    key = 'diagnostic_warn',
    group = 'WinbarDiagnostic_warn_Inactive',
    config = { fg = '#EED49F', bg = colors.lualine_section_bg_inactive },
  },
  diagnostic_info = {
    key = 'diagnostic_info',
    group = 'WinbarDiagnostic_info_Inactive',
    config = { fg = '#91D7E3', bg = colors.lualine_section_bg_inactive },
  },
  diagnostic_hint = {
    key = 'diagnostic_hint',
    group = 'WinbarDiagnostic_hint_Inactive',
    config = { fg = '#8BD5CA', bg = colors.lualine_section_bg_inactive },
  },
  lualine_bg = {
    key = 'lualine_bg',
    group = 'WinbarLualineBg_Inactive',
    config = { fg = colors.lualine_section_bg_inactive, bg = 'none' },
  },
  buf_modified = {
    key = 'buf_modified',
    group = 'WinbarBufModified_Inactive',
    config = { fg = '#f5a97f', bg = colors.lualine_section_bg_inactive },
  },
}

---@param hl_item_or_name HighlightGroup|string
---@param active? boolean
---@return string
local function hl_group_name(hl_item_or_name, active)
  local key = type(hl_item_or_name) == 'string' and hl_item_or_name or hl_item_or_name.key

  if active == nil then
    active = true
  end

  -- 1. Check if "hl" variable has a key with the name of hl_item.group -> "hl_active_item"
  local hl_active_item = hi[key]

  -- 2. If not, vim.notify warn and return a default hl group name
  if not hl_active_item then
    vim.notify('Highlight group not found: ' .. hl_item_or_name.group, vim.log.levels.WARN)
    return hi.text_white.group
  end

  --   If "active" argument is true, return: hl_active_item.group
  if active then
    return hl_active_item.group
  end

  --   If "active" argument is false, look in "hl_inactive" table for a key with the name of hl_item.group -> "hl_inactive_item"
  local hl_inactive_item = hi_inactive[key]

  if hl_inactive_item then
    return hl_inactive_item.group
  else
    return hl_active_item.group
  end
end

local inited = false

local function init()
  if not inited then
    for _, highlight_group in pairs(hi) do
      vim.api.nvim_set_hl(0, highlight_group.group, highlight_group.config)
    end

    for _, highlight_group in pairs(hi_inactive) do
      vim.api.nvim_set_hl(0, highlight_group.group, highlight_group.config)
    end

    inited = true
  end
end

---@param buf number
---@param active? boolean
---@return string[]
local function get_diagnostic_items(buf, active)
  local icons = { error = ' ', warn = '󰀪 ', info = '󰌶 ', hint = '󰋽 ' }
  local res = {}

  for severity, icon in pairs(icons) do
    local ct = #vim.diagnostic.get(buf, {
      severity = vim.diagnostic.severity[string.upper(severity)],
    })

    if ct > 0 then
      local hi_item = severity == 'error' and hi.diagnostic_error
        or severity == 'warn' and hi.diagnostic_warn
        or severity == 'info' and hi.diagnostic_info
        or hi.diagnostic_hint

      local hi_group = hl_group_name(hi_item, active)
      table.insert(res, { icon .. ct, hl = hi_group })
    end
  end

  if #res == 0 then
    local hi_group = hl_group_name(hi.diagnostic_ok, active)
    table.insert(res, { ' ', hl = hi_group })
  end

  return res
end

---@param buf number
---@param active? boolean
---@return string[]
local function get_harpoon_items(buf, active)
  local harpoon = require 'harpoon'
  local h_items = harpoon:list().items
  local bufname = vim.api.nvim_buf_get_name(buf)

  local res = {}

  for item_idx, item in ipairs(h_items) do
    local is_last = item_idx == #h_items

    if item.context.bufname == bufname then
      local hi_group = hl_group_name(hi.harpoon_active, active)
      table.insert(res, {
        item_idx .. (is_last and '' or ' '),
        hl = hi_group,
      })
    else
      local hi_group = hl_group_name(hi.harpoon_inactive, active)
      table.insert(res, { item_idx .. (is_last and '' or ' '), hl = hi_group })
    end
  end

  if #res > 0 then
    local hi_group = hl_group_name(hi.harpoon_icon, active)
    table.insert(res, 1, { '󰛢 ', hl = hi_group })
  end

  return res
end

---@param active? boolean
---@return string
function M.float_right_status_render(active)
  init()

  local buf = vim.api.nvim_get_current_buf()
  local d_items = get_diagnostic_items(buf, active)
  local h_items = get_harpoon_items(buf, active)

  if #d_items > 0 and #h_items > 0 then
    local hi_group = hl_group_name(hi.harpoon_inactive, active)
    table.insert(d_items, { ' |', hl = hi_group })
  end

  if vim.bo.modified then
    local sep_hl = hl_group_name(hi.harpoon_inactive, active)
    local buf_mod_hl = hl_group_name(hi.buf_modified, active)

    table.insert(d_items, 1, { '| ', hl = sep_hl })
    table.insert(d_items, 1, { '  ', hl = buf_mod_hl })
  end

  local all_items = vim.list_extend(d_items, h_items)

  local bg_hi_group = hl_group_name(hi.lualine_bg, active)
  table.insert(all_items, 1, { '', hl = bg_hi_group })
  table.insert(all_items, { '', hl = bg_hi_group })

  local res = table.concat(
    vim.tbl_map(function(item)
      return util.hi_text(item[1], item.hl)
    end, all_items),
    ''
  )

  return res
end

---@return string
function M.neo_tree_preview_render()
  local buf = vim.api.nvim_get_current_buf()
  local bufname = vim.api.nvim_buf_get_name(buf)
  -- Get relative to cwd
  local fname = vim.fn.fnamemodify(bufname, ':~:.')
  return util.hi_text('~ ' .. fname .. '%=', hi.neo_tree_preview.group)
end

---@param active boolean
function M.make_float_right_status_component(active)
  return {
    function()
      return M.float_right_status_render(active)
    end,
    padding = { left = 0, right = 0 },
    separator = { left = '', right = '' },
    cond = function()
      return not util.is_neo_tree()
    end,
  }
end

---@param active_hl boolean
function M.make_pretty_path_component(active_hl)
  init()

  return {
    'pretty_path',
    icon_show_inactive = true,
    path_sep = ' ',
    providers = { require '_lazy.ui.lualine.pretty-path-provider' },
    directories = {
      enable = true,
      shorten = true,
      max_depth = 4,
    },
    color = hl_group_name(hi.file, active_hl),
    separator = { left = '', right = '' },
    padding = { left = 0, right = 0 },
    cond = function()
      return not util.is_neo_tree()
    end,
    fmt = function(str)
      local buf = vim.api.nvim_get_current_buf()
      if util.is_scratch_buffer(buf) then
        return util.get_scratch_name(buf)
      end

      return str
    end,
  }
end

M.neo_tree_preview_component = {
  M.neo_tree_preview_render,
  padding = { left = 0, right = 0 },
  separator = { left = '', right = '' },
  cond = function()
    return util.is_neo_tree_preview()
  end,
}

return M
