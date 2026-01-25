---@diagnostic disable: missing-fields, duplicate-set-field

return {
  'folke/snacks.nvim',
  priority = 1000,
  lazy = false,
  config = function()
    local snacks_picker = require '_lazy.navigation.snacks-picker'
    local snacks_notifier = require '_lazy.ui.snacks.snacks-notifier'
    local snacks_indent = require '_lazy.ui.snacks.snacks-indent'
    local snacks_input = require '_lazy.ui.snacks.snacks-input'
    local snacks_scratch = require '_lazy.ui.snacks.snacks-scratch'
    local snacks_terminal = require '_lazy.ui.snacks.snacks-terminal'

    require('snacks').setup {
      picker = snacks_picker.options,
      notifier = snacks_notifier.options,
      indent = snacks_indent.options,
      scratch = snacks_scratch.options,
      terminal = snacks_terminal.options,
      scroll = { enabled = true },
      words = { enabled = true },
      dashboard = { enabled = true },
      input = { enabled = true, icon_pos = 'title' },
      statuscolumn = { enabled = true },
      win = {
        on_win = function(win)
          if win.opts.position == 'right' or win.opts.position == 'left' then
            vim.cmd 'wincmd ='
          end
        end,
      },
      styles = {
        terminal = snacks_terminal.styles,
        input = snacks_input.styles,
        scratch = snacks_scratch.styles,
      },
    }

    _G.dd = Snacks.debug.inspect

    if vim.fn.has 'nvim-0.11' == 1 then
      vim._print = function(_, ...)
        dd(...)
      end
    else
      vim.print = dd
    end

    snacks_notifier.setup()
    snacks_picker.setup()
    snacks_scratch.setup()
    snacks_indent.setup()
    snacks_terminal.setup()

    vim.keymap.set('n', ']]', function()
      Snacks.words.jump(vim.v.count1)
    end, { desc = 'Next word (reference)' })

    vim.keymap.set('n', '[[', function()
      Snacks.words.jump(-vim.v.count1)
    end, { desc = 'Prev word (reference)' })
  end,
}
