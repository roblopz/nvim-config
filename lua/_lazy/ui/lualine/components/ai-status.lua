local util = require '_lazy.ui.lualine.components.util'

local M = {}

---@type table<string, HighlightGroup>
local satusline_hl = {
  plan = {
    key = 'plan',
    group = 'LualineCustomAiIndicator_plan',
    config = { fg = '#7dc4e4', bg = '#36394E', bold = true },
  },
  build = {
    key = 'build',
    group = 'LualineCustomAiIndicator_build',
    config = { fg = '#c6a0f6', bg = '#36394E', bold = true },
  },
  unknown = {
    key = 'unknown',
    group = 'LualineCustomAiIndicator_unknown',
    config = { fg = '#eed49f', bg = '#36394E', bold = true },
  },
}

local inited = false

local function init()
  if not inited then
    vim.api.nvim_set_hl(0, satusline_hl.plan.group, satusline_hl.plan.config)
    vim.api.nvim_set_hl(0, satusline_hl.build.group, satusline_hl.build.config)
    vim.api.nvim_set_hl(0, satusline_hl.unknown.group, satusline_hl.unknown.config)
    inited = true
  end
end

local function statusline_opencode_render()
  local opencode_state = require('opencode-sync').state
  local mode = opencode_state.agent
  --
  local hi_group = mode == 'build' and satusline_hl.build.group or satusline_hl.plan.group
  if mode == 'unknown' then
    hi_group = satusline_hl.unknown.group
  end
  --
  local mode_text = ({
    ['build'] = 'Build Agent',
    ['plan'] = 'Plan Agent',
    ['unknown'] = 'Disconnected',
  })[mode]

  local model_str = ''
  if mode ~= 'unknown' then
    model_str = ' - ' .. opencode_state.agent_model.model_name
  end
  --
  local text = '󱙺 ' .. mode_text .. model_str
  return util.hi_text(text, hi_group)
end

local function statusline_claude_render()
  local is_connected = require('claudecode').is_claude_connected()
  local hl_group = is_connected and satusline_hl.plan.group or satusline_hl.unknown.group
  local text = '󱙺  Claude ' .. (is_connected and 'Connected' or 'Disconnected')
  return util.hi_text(text, hl_group)
end

---@return string
function M.statusline_render()
  init()

  local opencode_enabled = require('_lazy.ai.opencode-sync').enabled
  if opencode_enabled == true or opencode_enabled == nil then
    return statusline_opencode_render()
  end

  local claude_enabled = require('_lazy.ai.claude').enabled
  if claude_enabled == true or claude_enabled == nil then
    return statusline_claude_render()
  end

  return util.hi_text('󱙺  Disabled', satusline_hl.unknown.group)
end

return M
