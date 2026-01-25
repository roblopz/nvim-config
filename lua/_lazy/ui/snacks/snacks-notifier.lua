---@module 'snacks'

local M = {}

---@type snacks.notifier.Config|{}
M.options = {
  enabled = true,
  timeout = 5000,
  level = vim.log.levels.DEBUG,
  style = 'fancy',
  sort = { 'added', 'level' },
  icons = {
    error = ' ',
    warn = ' ',
    info = ' ',
    debug = ' ',
    trace = '󰳟 ',
  },
}

function M.setup()
  local font_color = '#cad3f5'
  vim.api.nvim_set_hl(0, 'SnacksNotifierSuccess', { fg = font_color })
  vim.api.nvim_set_hl(0, 'SnacksNotifierMsgSuccess', { fg = font_color })
  vim.api.nvim_set_hl(0, 'SnacksNotifierTitleSuccess', { fg = font_color })
  vim.api.nvim_set_hl(0, 'SnacksNotifierBorderSuccess', { fg = '#4F6752' })
  vim.api.nvim_set_hl(0, 'SnacksNotifierFooterSuccess', { fg = '#4F6752' })
  vim.api.nvim_set_hl(0, 'SnacksNotifierIconSuccess', { fg = '#a9dc76' })

  vim.api.nvim_set_hl(0, 'SnacksNotifierInfo', { fg = font_color })
  vim.api.nvim_set_hl(0, 'SnacksNotifierMsgInfo', { fg = font_color })
  vim.api.nvim_set_hl(0, 'SnacksNotifierTitleInfo', { fg = font_color })
  vim.api.nvim_set_hl(0, 'SnacksNotifierBorderInfo', { fg = '#4A5568' })
  vim.api.nvim_set_hl(0, 'SnacksNotifierFooterInfo', { fg = '#4A5568' })
  vim.api.nvim_set_hl(0, 'SnacksNotifierIconInfo', { fg = '#78B9F2' })

  vim.api.nvim_set_hl(0, 'SnacksNotifierWarn', { fg = font_color })
  vim.api.nvim_set_hl(0, 'SnacksNotifierMsgWarn', { fg = font_color })
  vim.api.nvim_set_hl(0, 'SnacksNotifierTitleWarn', { fg = font_color })
  vim.api.nvim_set_hl(0, 'SnacksNotifierBorderWarn', { fg = '#8B5A2B' })
  vim.api.nvim_set_hl(0, 'SnacksNotifierFooterWarn', { fg = '#8B5A2B' })
  vim.api.nvim_set_hl(0, 'SnacksNotifierIconWarn', { fg = '#E5B567' })

  vim.api.nvim_set_hl(0, 'SnacksNotifierError', { fg = font_color })
  vim.api.nvim_set_hl(0, 'SnacksNotifierMsgError', { fg = font_color })
  vim.api.nvim_set_hl(0, 'SnacksNotifierTitleError', { fg = font_color })
  vim.api.nvim_set_hl(0, 'SnacksNotifierBorderError', { fg = '#8B4A47' })
  vim.api.nvim_set_hl(0, 'SnacksNotifierFooterError', { fg = '#8B4A47' })
  vim.api.nvim_set_hl(0, 'SnacksNotifierIconError', { fg = '#E67E80' })

  vim.api.nvim_set_hl(0, 'SnacksNotifierTitle', { fg = font_color })
  vim.api.nvim_set_hl(0, 'SnacksNotifierTitleDebug', { fg = font_color })
  vim.api.nvim_set_hl(0, 'SnacksNotifierMsgDebug', { fg = font_color })
  vim.api.nvim_set_hl(0, 'SnacksNotifierBorderDebug', { fg = '#6B4C7A' })
  vim.api.nvim_set_hl(0, 'SnacksNotifierFooterDebug', { fg = '#6B4C7A' })
  vim.api.nvim_set_hl(0, 'SnacksNotifierIconDebug', { fg = '#C89BDF' })

  local snack_notify = Snacks.notifier.notify

  ---@param msg string
  ---@param level? snacks.notifier.level|number
  ---@param opts? snacks.notifier.Notif.opts
  ---@diagnostic disable-next-line: duplicate-set-field
  Snacks.notifier.notify = function(msg, level, opts)
    if level == 'success' and (opts == nil or not opts.hl) then
      opts = opts or {}
      opts.icon = ' '
      opts.hl = {
        border = 'SnacksNotifierBorderSuccess',
        footer = 'SnacksNotifierFooterSuccess',
        icon = 'SnacksNotifierIconSuccess',
        msg = 'SnacksNotifierMsgSuccess',
        title = 'SnacksNotifierTitleSuccess',
      }
    end

    return snack_notify(msg, level, opts)
  end

  ---@diagnostic disable-next-line: duplicate-set-field
  vim.notify = function(msg, level, opts)
    vim.notify = Snacks.notifier.notify
    return Snacks.notifier.notify(msg, level, opts)
  end
end

return M
