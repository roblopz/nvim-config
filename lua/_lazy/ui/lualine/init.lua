return {
  'nvim-lualine/lualine.nvim',
  enabled = true,
  dependencies = {
    'nvim-tree/nvim-web-devicons',
    'bwpge/lualine-pretty-path',
  },
  config = function()
    vim.cmd 'set cmdheight=0'
    vim.cmd 'set showtabline=0'

    local theme = vim.tbl_extend('keep', require 'lualine.themes.catppuccin', {
      terminal = {
        a = { bg = '#ef9f76', fg = '#24273a', gui = 'bold' },
      },
    })

    local ai = require '_lazy.ui.lualine.components.ai-status'
    local winbar = require '_lazy.ui.lualine.components.winbar'
    local status = require '_lazy.ui.lualine.components.status'

    ---@param active boolean
    local function make_winbar(active)
      return {
        lualine_a = {
          winbar.neo_tree_preview_component,
        },
        lualine_b = { winbar.make_pretty_path_component(active) },
        lualine_c = {},
        lualine_x = {},
        lualine_y = { winbar.make_float_right_status_component(active) },
        lualine_z = {},
      }
    end

    require('lualine').setup {
      options = {
        theme = theme,
        globalstatus = true,
        component_separators = { left = '', right = '' },
        section_separators = { left = '', right = '' },
        disabled_filetypes = {
          statusline = { 'snacks_dashboard' },
          winbar = { 'snacks_dashboard' },
        },
      },
      extensions = {
        'quickfix',
        'lazy',
        'mason',
        'neo-tree',
      },
      winbar = make_winbar(true),
      inactive_winbar = make_winbar(false),
      sections = {
        lualine_a = { 'mode' },
        lualine_b = { ai.statusline_render },
        lualine_c = {
          {
            'filename',
            file_status = true,
            newfile_status = false,
            path = 1,
            symbols = {
              modified = '[+]',
              readonly = '[-]',
              unnamed = '[No Name]',
              newfile = '[New]',
            },
          },
        },
        lualine_x = { 'branch', 'lsp_status' },
        lualine_y = { status.tabs_render, status.dynamic_render },
        lualine_z = { 'location' },
      },
    }
  end,
}
