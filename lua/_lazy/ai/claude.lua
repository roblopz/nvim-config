return {
  'coder/claudecode.nvim',
  dependencies = { 'folke/snacks.nvim' },
  config = function()
    require('claudecode').setup {
      ---@diagnostic disable-next-line: missing-fields
      terminal = {
        provider = 'none', -- no UI actions; server + tools remain available
      },
    }

    vim.keymap.set('n', '<leader>ab', '<cmd>ClaudeCodeAdd %<cr>', { desc = 'Apend buffer to prompt' })
    vim.keymap.set('v', '<leader>aa', '<cmd>ClaudeCodeSend<cr>', { desc = 'Append selection to prompt' })
  end,
}
