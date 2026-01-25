local util = require 'ai-ctx-builder.core.util'

---@module 'snacks'

local M = {}

---@param ctx_source FileCtxSource
---@param callback fun(result: FileCtxSource|nil)
---@return boolean, snacks.win|nil
function M.float_pick_ctx(ctx_source, callback)
  if not Snacks or not Snacks.win then
    M.notify('Snacks.win is not available', vim.log.levels.ERROR)
    callback(nil)
    return false, nil
  end

  ---@type integer[]
  local picked_pos
  local accepted = false
  local finished = false

  local preview_buf = util.create_preview_buffer(ctx_source.path)
  if not preview_buf then
    callback(nil)
    return false, nil
  end

  local function finish(result)
    if finished then
      return
    end

    finished = true
    if preview_buf and vim.api.nvim_buf_is_valid(preview_buf) then
      pcall(vim.api.nvim_buf_delete, preview_buf, { force = true })
    end

    local ok_cb, err = pcall(callback, result)
    if not ok_cb then
      vim.schedule(function()
        vim.notify(err, vim.log.levels.ERROR, { title = M.notify_title })
      end)
    end
  end

  local function exit_visual_mode()
    if vim.fn.mode():match '[vV\22]' then
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<Esc>', true, false, true), 'x', true)
    end
  end

  ---@param buf integer
  ---@return { from: CursorLC, to: CursorLC, kind: string }|nil
  local function get_selection(buf)
    local mode = vim.fn.mode()
    local kind = (mode == 'V' and 'line') or (mode == 'v' and 'char') or (mode == '\22' and 'block')

    if not kind then
      return nil
    end

    exit_visual_mode()

    local from = vim.api.nvim_buf_get_mark(buf, '<')
    local to = vim.api.nvim_buf_get_mark(buf, '>')

    if from[1] > to[1] or (from[1] == to[1] and from[2] > to[2]) then
      from, to = to, from
    end

    return {
      from = { from[1], from[2] },
      to = { to[1], to[2] },
      kind = kind,
    }
  end

  ---@type { from: CursorLC, to: CursorLC, kind: string }?
  local picked_range

  ---@type snacks.win.Config
  local base_win_opts = {
    buf = preview_buf,
    width = 0.7,
    height = 0.7,
    border = 'rounded',
    zindex = 100,
    enter = true,
    title = ctx_source.path,
    footer = '<C-o> to capture line/selection context',
    footer_pos = 'center',
    keys = {
      q = 'close',
      ['<Esc>'] = 'close',
      ['<C-o>'] = {
        ---@diagnostic disable-next-line: assign-type-mismatch
        function(self)
          picked_pos = vim.api.nvim_win_get_cursor(self.win)
          picked_range = get_selection(self.buf)
          accepted = true
          self:close()
        end,
        mode = { 'n', 'v' },
      },
    },
  }

  local ok, float = pcall(function()
    local res = Snacks.win(base_win_opts)
    if res then
      vim.cmd 'stopinsert'
    end
    return res
  end)

  if not ok or not float then
    M.notify('Failed to open floating window', vim.log.levels.ERROR)
    finish(nil)
    return false, nil
  end

  local initial = ctx_source.start_cursor
  if initial and type(initial[1]) == 'number' then
    local line = math.max(initial[1], 1)
    local col = math.max(((initial[2] or 1) - 1), 0)
    pcall(vim.api.nvim_win_set_cursor, float.win, { line, col })
  end

  vim.api.nvim_create_autocmd('WinClosed', {
    pattern = tostring(float.win),
    once = true,
    callback = function()
      if not accepted or not picked_pos then
        finish(nil)
      else
        local new_ctx = vim.deepcopy(ctx_source)
        new_ctx.start_cursor = { picked_pos[1], (picked_pos[2] or 0) + 1 }

        if picked_range then
          local start_col = picked_range.from[2] >= 0 and picked_range.from[2] + 1 or nil
          local end_col = picked_range.to[2] >= 0 and picked_range.to[2] + 1 or nil
          if picked_range.kind == 'line' then
            start_col, end_col = nil, nil
          end
          new_ctx.start_cursor = { picked_range.from[1], start_col }
          new_ctx.end_cursor = { picked_range.to[1], end_col }
        else
          new_ctx.end_cursor = nil
        end

        finish(new_ctx)
      end
    end,
  })

  return true, float
end

return M
