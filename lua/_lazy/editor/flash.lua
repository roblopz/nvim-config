return {
  'folke/flash.nvim',
  event = 'VeryLazy',
  config = function()
    require('flash').setup {
      modes = {
        search = { enabled = false },
      },
    }

    vim.keymap.set({ 'n', 'x', 'o' }, 'gs', function()
      require('flash').jump()
    end, { desc = 'Flash Jump' })

    vim.keymap.set({ 'n', 'x', 'o' }, 'gS', function()
      require('flash').treesitter()
    end, { desc = 'Flash Treesitter' })

    vim.keymap.set({ 'n', 'x', 'o' }, '0gg', function()
      require('flash').jump {
        search = { mode = 'search', max_length = 0 },
        label = { after = { 0, 0 } },
        pattern = '^',
      }
    end, { desc = 'Flash jump line' })
  end,
}
