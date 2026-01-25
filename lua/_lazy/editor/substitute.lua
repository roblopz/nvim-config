return {
  'gbprod/substitute.nvim',
  dependencies = { 'gbprod/yanky.nvim' },
  opts = function()
    return {
      on_substitute = require('yanky.integration').substitute(),
      highlight_substituted_text = {
        enabled = true,
        timer = 400,
      },
      range = {
        prefix = 's',
        prompt_current_text = false,
        confirm = false,
        complete_word = false,
        motion1 = false,
        motion2 = false,
        suffix = '',
      },
      exchange = {
        motion = false,
        use_esc_to_cancel = true,
      },
    }
  end,
  config = function(_, opts)
    require('substitute').setup(opts)
    vim.keymap.set('n', 's', require('substitute').operator, { noremap = true })
    vim.keymap.set('n', 'ss', require('substitute').line, { noremap = true })
    vim.keymap.set('n', 'S', require('substitute').eol, { noremap = true })
    vim.keymap.set('x', 's', require('substitute').visual, { noremap = true })

    _G.prepend_star_register = function()
      -- Return the string to set the '*' register for the next command
      return '"*'
    end

    _G.prepend_del_register = function()
      -- Return the string to set the '_' register for the next command
      return '"_'
    end

    -- Map <Tab> in normal mode and visual mode to prepend the '*' register
    vim.api.nvim_set_keymap('n', '<Tab>', 'v:lua.prepend_star_register()', { noremap = true, expr = true, silent = true })
    vim.api.nvim_set_keymap('v', '<Tab>', 'v:lua.prepend_star_register()', { noremap = true, expr = true, silent = true })
    vim.api.nvim_set_keymap('n', '-', 'v:lua.prepend_del_register()', { noremap = true, expr = true, silent = true })
    vim.api.nvim_set_keymap('v', '-', 'v:lua.prepend_del_register()', { noremap = true, expr = true, silent = true })
  end,
}
