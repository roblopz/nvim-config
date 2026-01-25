local M = {}

function M.setup()
  vim.api.nvim_set_hl(0, 'DefIndentLine', { fg = '#545F62' })
  vim.api.nvim_set_hl(0, 'DefIndentScope', { fg = '#fc9867' })
  vim.api.nvim_set_hl(0, 'DefIndentRed', { fg = '#FF6D7E' })
  vim.api.nvim_set_hl(0, 'DefIndentBlue', { fg = '#7CD5F1' })
  vim.api.nvim_set_hl(0, 'DefIndentCyan', { fg = '#7CD5F1' })
  vim.api.nvim_set_hl(0, 'DefIndentGreen', { fg = '#A2E57B' })
  vim.api.nvim_set_hl(0, 'DefIndentOrange', { fg = '#FFB270' })
  vim.api.nvim_set_hl(0, 'DefIndentViolet', { fg = '#BAA0F8' })
  vim.api.nvim_set_hl(0, 'DefIndentYellow', { fg = '#FFED72' })
end

local chunk_indent_hl = {
  'DefIndentScope',
  'DefIndentYellow',
  'DefIndentGreen',
  'DefIndentCyan',
  'DefIndentViolet',
  'DefIndentRed',
  'DefIndentBlue',
  'DefIndentOrange',
}

---@type snacks.indent.Config|{}
M.options = {
  enabled = true,
  indent = {
    only_scope = false, -- only show indent guides of the scope
    only_current = false, -- only show indent guides in the current window
    char = '│',
    undeline = true,
    hl = 'DefIndentLine',
  },
  scope = {
    enabled = true,
    only_current = false,
    char = '│',
    hl = 'DefIndentScope',
  },
  chunk = {
    enabled = true,
    only_current = true,
    hl = chunk_indent_hl,
    char = {
      corner_top = '╭',
      corner_bottom = '╰',
      horizontal = '',
      vertical = '│',
      arrow = '▶',
    },
  },
  animate = {
    enabled = vim.fn.has 'nvim-0.10' == 1,
    style = 'out',
    easing = 'linear',
    duration = {
      step = 15,
      total = 300,
    },
  },
}

return M
