local M = {}

M.notify_title = '🛠️ AI Builder'

---@param path string
---@return integer|nil
function M.create_preview_buffer(path)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = 'wipe'
  vim.bo[buf].buftype = ''
  vim.bo[buf].buflisted = false
  vim.bo[buf].swapfile = false

  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok then
    M.notify(('Could not read file: %s'):format(path), vim.log.levels.ERROR)
    return nil
  end

  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].readonly = true

  local ft = vim.filetype.match { buf = buf, filename = path }
  if ft then
    vim.bo[buf].filetype = ft
  end

  return buf
end

---@param text string | string[]
---@param text string
function M.put_text(text)
  if type(text) == 'string' then
    ---@diagnostic disable-next-line: cast-local-type
    text = { text }
  end

  vim.api.nvim_put(text, 'c', true, true)
end

---@param msg string
---@param level integer?
---@param opts table?
function M.notify(msg, level, opts)
  opts = opts or {}
  opts.title = opts.title or M.notify_title
  vim.notify(msg, level or vim.log.levels.INFO, opts)
end

---@param content string
---@param regs string[]
---@param notify? boolean
---@return nil
function M.set_regs(content, regs, notify)
  notify = type(notify) == 'boolean' and notify or true

  if not content then
    M.notify('No content to set registers', vim.log.levels.WARN)
    return
  end

  if not regs or #regs == 0 then
    M.notify('No registers to set', vim.log.levels.WARN)
    return
  end

  for _, reg in ipairs(regs) do
    vim.fn.setreg(reg, content)
  end

  if notify then
    local registers_str = '<' .. table.concat(regs, ',') .. '>'
    M.notify(string.format('%s -> %s', content, registers_str), vim.log.levels.INFO)
  end
end

return M
