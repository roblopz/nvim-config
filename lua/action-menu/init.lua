---@class ActionItem
---@field description string|fun(): string
---@field cb fun(picker: snacks.Picker): boolean? abort
---@field show? fun(action: ActionItem): boolean

---@module 'snacks'

local M = {}

---@type ActionItem[]
local actions = {
  {
    description = 'Reload Colorizer',
    cb = function()
      vim.cmd 'ColorizerReloadAllBuffers'
    end,
  },
  {
    description = 'Retab',
    cb = function(picker)
      local buf = vim.api.nvim_win_get_buf(picker.main)

      vim.api.nvim_buf_call(buf, function()
        vim.cmd 'retab'
        vim.cmd [[%s/\t/  /g]]
      end)
    end,
  },
  {
    description = function()
      local current_win = vim.api.nvim_get_current_win()
      return vim.w[current_win].lua_runnable_keymap_set and 'Disable runnable (lua)' or 'Enable runnable (lua)'
    end,
    cb = function(picker)
      local winid = picker.main
      local bufnr = vim.api.nvim_win_get_buf(winid)
      local keymap_set = vim.w[winid].lua_runnable_keymap_set

      if not keymap_set then
        vim.keymap.set('n', '<CR>', function()
          Snacks.debug.run { buf = bufnr, name = 'Debug' }
        end, { buffer = bufnr, desc = 'Run lua buffer' })

        vim.w[winid].lua_runnable_keymap_set = true
        vim.notify('Runnable enabled (<CR> to run)', 'debug', { title = 'Nvim Actions' })
      else
        vim.keymap.del('n', '<CR>', { buffer = bufnr })
        vim.w[winid].lua_runnable_keymap_set = nil
        vim.notify('Runnable disabled', 'debug', { title = 'Nvim Actions' })
      end
    end,
    show = function()
      return vim.bo.ft == 'lua'
    end,
  },
  {
    description = 'Delete hidden buffers',
    cb = function()
      Snacks.bufdelete.delete {
        filter = function(bufnr)
          return vim.fn.bufwinnr(bufnr) == -1
        end,
      }
    end,
    show = function()
      local hidden = {}
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        local scan = vim.bo[buf].buflisted and vim.bo[buf].buftype ~= 'nofile'

        if scan then
          local info = vim.fn.getbufinfo(buf)[1]
          if info.hidden == 1 or #(info.windows or {}) == 0 then
            table.insert(hidden, buf)
          end
        end
      end

      return #hidden > 0
    end,
  },
  {
    description = 'Delete current buffer',
    cb = function(picker)
      Snacks.bufdelete.delete(vim.api.nvim_win_get_buf(picker.main))
    end,
  },
}

function M.pick()
  local shown_actions = vim.tbl_filter(function(action)
    return not action.show or action.show(action)
  end, actions)

  ---@param action ActionItem
  ---@return string
  local function get_action_description(action)
    if type(action.description) == 'function' then
      return action.description()
    else
      ---@cast action { description: string }
      return action.description
    end
  end

  Snacks.picker.pick {
    title = 'Scratches',
    layout = function()
      local ret = Snacks.picker.config.layout 'vscode'
      ret.layout.height = 4 + #actions
      ret.layout.max_height = 30
      return ret
    end,
    items = vim.tbl_map(function(action)
      return vim.tbl_extend('force', action, { text = get_action_description(action) })
    end, shown_actions),
    format = function(action)
      return { { action.text, '@label' } }
    end,
    actions = {
      confirm = function(picker, _, _)
        local action = picker:selected({ fallback = true })[1]
        local abort = action.cb(picker)

        if not abort then
          picker:close()
        end
      end,
    },
  }
end

return M
