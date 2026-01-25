return {
  {
    'folke/todo-comments.nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = { signs = false },
  },
  {
    'window-clone',
    name = 'window-clone',
    dir = vim.fn.stdpath 'config' .. '/lua/window-clone',
    dev = true,
    config = function()
      require('window-clone').setup()
    end,
  },
  {
    name = 'action-menu',
    dir = vim.fn.stdpath 'config' .. '/lua/action-menu',
    main = 'init',
    dev = true,
    config = function()
      vim.keymap.set('n', '<leader>sa', function()
        require('action-menu').pick()
      end, { desc = 'Pick [A]ction' })
    end,
  },
  {
    'norcalli/nvim-colorizer.lua',
    config = function()
      require('colorizer').setup(nil, {
        names = false,
        css_fn = true,
      })
    end,
  },
  {
    'catppuccin/nvim',
    name = 'catppuccin',
    priority = 3000,
    config = function()
      require('catppuccin').setup {
        flavour = 'macchiato',
        background = { dark = 'macchiato' },
        transparent_background = true,
        float = {
          transparent = true,
          solid = true,
        },
        default_integrations = true,
        auto_integrations = true,
      }

      vim.cmd.colorscheme 'catppuccin-macchiato'

      local visualYank = { bg = '#667980' }
      for group, p in pairs {
        Search = { bg = '#f5a97f', fg = '#181926', bold = true },
        CurSearch = { bg = '#ed8796', fg = '#1e2030', bold = true },
        YankyPut = visualYank,
        YankyYanked = visualYank,
        SubstituteRange = visualYank,
        SubstituteExchange = visualYank,
        SubstituteSubstituted = visualYank,
      } do
        vim.api.nvim_set_hl(0, group, { fg = p.fg, bg = p.bg, bold = p.gui == 'bold' })
      end
    end,
  },
  -- TODO: organize
  require '_lazy.ui.snacks',
  require '_lazy.ui.win-pick',
  require '_lazy.ui.lualine',
  require '_lazy.ui.noice',
}
