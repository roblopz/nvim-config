---@alias ScratchPickerItem snacks.picker.finder.Item | { item: snacks.scratch.File }

local M = {
  ---@type snacks.scratch.Config|{}
  options = {
    enabled = true,
    win = {
      width = 0.4,
      height = 0.6,
    },
  },
}

---@type snacks.win.Config
M.styles = {
  b = { is_scratch = true },
}

local function get_ft_from_filename(filename)
  local bufnr = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_name(bufnr, filename)
  local ft = vim.filetype.match { buf = bufnr }
  vim.api.nvim_buf_delete(bufnr, { force = true })
  return ft
end

local function get_current_cwd()
  return vim.fn.getcwd()
end

local function get_git_branch()
  local result = vim.system({ 'git', 'branch', '--show-current' }):wait()
  if result.code == 0 then
    return vim.trim(result.stdout)
  end
  return nil
end

---@param opts? { _sort_only_last_accessed: boolean }|{}
local function scratches_finder(opts)
  local scratchs = Snacks.scratch.list()
  local items = {} ---@type ScratchPickerItem[]

  for _, s in pairs(scratchs) do
    items[#items + 1] = {
      text = string.format('%s (%s)', s.name, vim.fn.fnamemodify(s.cwd, ':t')),
      file = s.file,
      title = s.name,
      ft = s.ft,
      label = s.branch,
      item = s,
    }
  end

  local current_cwd = get_current_cwd()
  local current_branch = get_git_branch()

  table.sort(items, function(a, b)
    ---@cast a ScratchPickerItem
    ---@cast b ScratchPickerItem

    if not opts or not opts._sort_only_last_accessed then
      -- Priority 1: CWD matching
      local a_cwd_match = a.item.cwd == current_cwd
      local b_cwd_match = b.item.cwd == current_cwd
      if a_cwd_match ~= b_cwd_match then
        return a_cwd_match
      end

      -- Priority 2: Branch matching (only if we have a current branch)
      if current_branch then
        local a_branch_match = a.item.branch == current_branch
        local b_branch_match = b.item.branch == current_branch
        if a_branch_match ~= b_branch_match then
          return a_branch_match
        end
      end
    end

    -- Priority 3: Last accessed time
    local a_sec = a.item.stat and a.item.stat.atime and a.item.stat.atime.sec or 0
    local a_nsec = a.item.stat and a.item.stat.atime and a.item.stat.atime.nsec or 0
    local b_sec = b.item.stat and b.item.stat.atime and b.item.stat.atime.sec or 0
    local b_nsec = b.item.stat and b.item.stat.atime and b.item.stat.atime.nsec or 0

    if a_sec ~= b_sec then
      return a_sec > b_sec
    end

    return a_nsec > b_nsec
  end)

  return items
end

---@param item ScratchPickerItem
local function scratch_formatter(item)
  local ret = {} ---@type snacks.picker.Highlight[]

  local icon, hl = Snacks.util.icon(item.ft, 'filetype')
  icon = Snacks.picker.util.align(icon, 3)
  ret[#ret + 1] = { icon, hl, virtual = true }
  Snacks.picker.highlight.format(item, item.text, ret, { lang = item.ft })

  if item.label then
    ret[#ret + 1] = { ' ' .. item.label, 'SnacksPickerLabel' }
    ret[#ret + 1] = { ' ', virtual = true }
  end

  return ret
end

---@type snacks.picker.Action.spec
local function open_scratch_action(picker, _, action)
  if vim.fn.mode():sub(1, 1) == 'i' then
    vim.cmd.stopinsert()
    vim.schedule(function()
      open_scratch_action(picker, _, action)
    end)

    return
  end

  ---@type ScratchPickerItem[]
  local items = picker:selected { fallback = true }
  if #items == 0 then
    return
  end

  picker:close()
  local scratch = items[1].item

  Snacks.scratch.open {
    name = scratch.name,
    ft = scratch.ft,
    file = scratch.file,
  }
end

---@type snacks.picker.Action.spec
local function delete_scratch_action(picker, _, _)
  picker.preview:reset()

  for _, item in ipairs(picker:selected { fallback = true }) do
    if item.file then
      local bufnr = vim.fn.bufnr(item.file)
      if bufnr ~= -1 then
        Snacks.bufdelete.delete(bufnr)
      end

      ---@diagnostic disable-next-line: undefined-field
      local success, err = vim.loop.fs_unlink(item.file)
      if not success then
        vim.notify('Error deleting file: ' .. err, vim.log.levels.ERROR)
      end
    end
  end

  picker.list:set_selected()
  picker.list:set_target()
  picker:find()
end

local function scratch_list()
  Snacks.picker.pick {
    title = 'Scatches',
    preview = 'file',
    layout = 'dropdown',
    finder = scratches_finder,
    format = scratch_formatter,
    actions = {
      open_scratch = open_scratch_action,
      delete_scratch = delete_scratch_action,
    },
    win = {
      input = {
        keys = {
          ['<CR>'] = { 'open_scratch', mode = { 'i', 'n' }, desc = 'Open scratch' },
          ['<M-d>'] = { 'delete_scratch', mode = { 'i', 'n' }, desc = 'Delete scratch' },
        },
      },
    },
  }
end

local function new_scratch()
  ---@param name string
  ---@param ft string
  local function open(name, ft)
    Snacks.scratch.open { name = name, ft = ft }
  end

  vim.ui.input({
    prompt = 'Scratch name:',
    default = '',
  }, function(name)
    if not name or name == '' then
      return
    end

    local infered_ft = get_ft_from_filename(name)
    if infered_ft then
      open(name, infered_ft)
      return
    end

    vim.ui.input({
      prompt = 'Scratch filetype:',
      default = 'markdown',
    }, function(ft)
      if ft and ft ~= '' then
        open(name, ft)
      end
    end)
  end)
end

function M.setup()
  -- catppuccin Teal (machiato)
  vim.api.nvim_set_hl(0, 'FloatTitle', { fg = '#94e2d5', bg = 'none' })

  vim.keymap.set('n', '<leader>ssl', scratch_list, { desc = '[S]cratch [L]ist' })

  vim.keymap.set('n', '<leader>ssc', function()
    Snacks.scratch.open { name = 'Lua Scratch', ft = 'lua' }
  end, { desc = '[S]cratch [C]ode - lua' })

  vim.keymap.set('n', '<leader>ssn', new_scratch, { desc = '[S]cratch [N]ew' })

  vim.keymap.set('n', '<leader>sst', function()
    local scratches = scratches_finder { _sort_only_last_accessed = true }
    if #scratches > 0 then
      local scratch = scratches[1].item

      Snacks.scratch.open {
        name = scratch.name,
        ft = scratch.ft,
        file = scratch.file,
      }
    end
  end, { desc = '[S]cratch [T]oggle last' })
end

return M
