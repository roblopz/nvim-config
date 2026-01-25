return {
  'gbprod/yanky.nvim',
  -- stylua: ignore start
  keys = {
    { "y", "<Plug>(YankyYank)", mode = { "n", "x" }, desc = "Yank text" },
    { "p", "<Plug>(YankyPutAfter)", mode = { "n", "x" }, desc = "Put yanked text after cursor" },
    { "P", "<Plug>(YankyPutBefore)", mode = { "n", "x" }, desc = "Put yanked text before cursor" },
    { "[y", "<Plug>(YankyCycleForward)", mode = { "n", "x" }, desc = "Cycle forward through yank history" },
    { "]y", "<Plug>(YankyCycleBackward)", mode = { "n", "x" }, desc = "Cycle backward through yank history" },
    { "]p", "<Plug>(YankyPutIndentAfterLinewise)", mode = { "n", "x" }, desc = "Put after current line" },
    { "[p", "<Plug>(YankyPutIndentBeforeLinewise)", mode = { "n", "x" }, desc = "Put before current line" },
    { ">p", "<Plug>(YankyPutAfterCharwiseJoined)", mode = { "n", "x" }, desc = "Put after, charwise" },
    { "<p", "<Plug>(YankyPutBeforeCharwiseJoined)", mode = { "n", "x" }, desc = "Put before, charwise" },
  },
  -- stylua: ignore end
  config = function()
    require('yanky').setup {
      highlight = { timer = 400, on_put = true, on_yank = true },
      ring = { storage = 'shada' },
    }

    ---Transfer content between registers
    ---@param source_reg string The source register
    ---@param target_reg string The target register to transfer to
    local function transfer_to(source_reg, target_reg)
      -- Get content and type from source register
      local content = vim.fn.getreg(source_reg)
      local regtype = vim.fn.getregtype(source_reg)

      if content == '' then
        vim.notify(string.format('Register "%s" is empty', source_reg), vim.log.levels.WARN, { title = 'Register Transfer' })
        return
      end

      -- Transfer to target register
      vim.fn.setreg(target_reg, content, regtype)

      -- Show notification with preview
      local preview = content:gsub('\n', '\\n'):sub(1, 50)
      if #content > 50 then
        preview = preview .. '...'
      end

      local title = string.format('Reg transfer %s → %s', source_reg, target_reg)
      vim.notify(preview, vim.log.levels.INFO, { title = title })
    end

    ---@module 'snacks'

    -- Interactive/smart register transfer
    vim.keymap.set('n', '<leader>yx', function()
      local source_reg = nil
      local target_reg = nil

      Snacks.picker.registers {
        title = 'Source Register',
        layout = 'select',
        on_close = function()
          source_reg = nil
          target_reg = nil
        end,
        confirm = function(picker)
          local items = picker:selected { fallback = true }
          if #items == 0 then
            return
          end

          if source_reg == nil then
            source_reg = items[1].reg
            picker.title = source_reg .. ' → ' .. 'Target Register...'
            picker:update_titles()
          else
            if items[1].reg == source_reg then
              vim.notify('Same register selected', vim.log.levels.WARN, { title = 'Register Transfer' })
              return
            end

            target_reg = items[1].reg
            transfer_to(source_reg, target_reg)
            picker:close()
          end
        end,
      }
    end, { desc = 'Transfer register' })
  end,
}
