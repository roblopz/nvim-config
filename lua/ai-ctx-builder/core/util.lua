local M = {}

M.notify_title = 'AI prompt'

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

return M
