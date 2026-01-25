local M = {}

---@module 'snacks'

---@type snacks.terminal.Config
M.options = {}

---@type snacks.win.Config|{}
M.styles = {
  keys = {
    q = '',
    esc_noop = {
      '<esc>',
      function()
        return '<esc>'
      end,
      mode = 't',
      expr = true,
    },
    term_normal = {
      '<C-n>',
      function()
        vim.cmd 'stopinsert'
      end,
      mode = 't',
    },
    hide_term = {
      '<C-w>c',
      function(self)
        self:hide()
      end,
      mode = 't',
      desc = 'Hide terminal',
    },
    move_win_left = {
      '<M-S-Left>',
      function()
        vim.cmd 'wincmd h'
      end,
      mode = 't',
    },
    move_win_right = {
      '<M-S-Right>',
      function()
        vim.cmd 'wincmd l'
      end,
      mode = 't',
    },
    move_win_up = {
      '<M-S-Up>',
      function()
        vim.cmd 'wincmd k'
      end,
      mode = 't',
    },
    move_win_down = {
      '<M-S-Down>',
      function()
        vim.cmd 'wincmd j'
      end,
      mode = 't',
    },
  },
}

function M.test()
  Snacks.terminal.toggle(nil, {
    win = {
      width = 0.4,
      height = 0.5,
      position = 'float',
      border = 'rounded',
    },
  })
end

local function on_win(win)
  if win.opts.position == 'right' or win.opts.position == 'left' then
    vim.cmd 'wincmd ='
  end
end

function M.setup()
  vim.keymap.set('n', '<leader>stt', function()
    Snacks.terminal.toggle(nil, {
      auto_insert = false,
      win = {
        width = 0.4,
        height = 0.5,
        position = 'float',
        border = 'rounded',
      },
    })
  end, { desc = '[T]oggle terminal' })

  vim.keymap.set('n', '<leader>stl', function()
    Snacks.terminal.toggle(nil, {
      auto_insert = false,
      win = { width = 0.3, position = 'right', on_win = on_win },
    })
  end, { desc = '[T]oggle terminal - right' })

  vim.keymap.set('n', '<leader>stj', function()
    Snacks.terminal.toggle(nil, {
      auto_insert = false,
      win = { width = 0.3, position = 'bottom' },
    })
  end, { desc = '[T]oggle terminal - bottom' })

  vim.keymap.set('n', '<leader>stk', function()
    Snacks.terminal.toggle(nil, {
      auto_insert = false,
      win = { position = 'top' },
    })
  end, { desc = '[T]oggle terminal - top' })

  vim.keymap.set('n', '<leader>sth', function()
    Snacks.terminal.toggle(nil, {
      auto_insert = false,
      win = { width = 0.3, position = 'left', on_win = on_win },
    })
  end, { desc = '[T]oggle terminal - left' })
end

return M
