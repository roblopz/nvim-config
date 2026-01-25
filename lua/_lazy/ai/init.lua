return {
  require '_lazy.ai.codeium',
  require '_lazy.ai.opencode',
  require '_lazy.ai.opencode-sync',
  require '_lazy.ai.claude',
  {
    'ai-ctx',
    name = 'ai-ctx',
    dir = vim.fn.stdpath 'config' .. '/lua/ai-ctx',
    dev = true,
    config = function()
      local function copy_to_clipboard(value)
        local source_reg = vim.v.register
        local regtype = vim.fn.getregtype(source_reg)
        vim.fn.setreg(source_reg, value, regtype)

        -- Display register name (empty string means unnamed register ")
        local reg_display = source_reg == '' and '"' or source_reg
        vim.notify(value, vim.log.levels.INFO, { title = string.format('Copied (%s reg):', reg_display) })
      end

      vim.keymap.set('v', '<leader>y', function()
        copy_to_clipboard(require('ai-ctx').visual_selection())
      end, { desc = 'Yank selection context' })

      vim.keymap.set('n', '<leader>yf', function()
        copy_to_clipboard(vim.fn.fnamemodify(vim.fn.expand '%', ':.'))
      end, { desc = 'Yank file path (relative to cwd)' })

      vim.keymap.set('n', '<leader>yF', function()
        copy_to_clipboard(vim.fn.expand '%:p')
      end, { desc = 'Yank full file path' })

      vim.keymap.set('n', '<leader>yb', function()
        copy_to_clipboard(require('ai-ctx').buffer())
      end, { desc = 'Yank buffer context' })

      vim.keymap.set('n', '<leader>yB', function()
        copy_to_clipboard(require('ai-ctx').buffers())
      end, { desc = 'Yank open buffers context' })

      vim.keymap.set('n', '<leader>yc', function()
        copy_to_clipboard(require('ai-ctx').cursor_position())
      end, { desc = 'Yank cursor context' })

      vim.keymap.set('n', '<leader>yd', function()
        copy_to_clipboard(require('ai-ctx').diagnostics())
      end, { desc = 'Yank diagnostics context' })

      vim.keymap.set('n', '<leader>yq', function()
        copy_to_clipboard(require('ai-ctx').quickfix())
      end, { desc = 'Yank quickfix context' })
    end,
  },
}
