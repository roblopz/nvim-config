local function codeium_enabled()
  local ok, codeium = pcall(require, "codeium")
  return ok and codeium.s and codeium.s.enabled or false
end

---@param bufnr integer
local function maybe_complete_if_idle(bufnr)
  local ok, vt = pcall(require, "codeium.virtual_text")
  if not ok or not codeium_enabled() then
    return
  end

  if vt.filetype_enabled and not vt.filetype_enabled(bufnr) then
    return
  end

  if vt.get_current_completion_item() ~= nil then
    return
  end

  local status = vt.status and vt.status().state or "idle"
  if status ~= "idle" then
    return
  end

  vt.complete()
end

local schedule_tokens = {} ---@type table<number, integer>

---@param bufnr integer
---@param token integer
---@param retries integer
local function trigger_next_suggestion(bufnr, token, retries)
  if schedule_tokens[bufnr] ~= token then
    return
  end
  if not vim.api.nvim_buf_is_valid(bufnr) or vim.api.nvim_get_current_buf() ~= bufnr then
    return
  end
  if not vim.api.nvim_get_mode().mode:match("^[iR]") then
    return
  end

  local ok, vt = pcall(require, "codeium.virtual_text")
  if not ok or not codeium_enabled() then
    return
  end
  if vt.filetype_enabled and not vt.filetype_enabled(bufnr) then
    return
  end

  local status = vt.status and vt.status().state or "idle"
  if status == "waiting" and retries < 5 then
    vim.defer_fn(function()
      trigger_next_suggestion(bufnr, token, retries + 1)
    end, 80)
    return
  end

  vt.clear()
  vt.complete({ bufnr = bufnr })
end

---@param bufnr integer
---@param delay integer?
local function schedule_next_suggestion(bufnr, delay)
  schedule_tokens[bufnr] = (schedule_tokens[bufnr] or 0) + 1
  local token = schedule_tokens[bufnr]
  vim.defer_fn(function()
    trigger_next_suggestion(bufnr, token, 0)
  end, delay or 130)
end

---@param bufnr integer?
local function ensure_codeium_on_and_complete(bufnr)
  local codeium = require("codeium")
  if not codeium_enabled() then
    codeium.enable()
  end
  maybe_complete_if_idle(bufnr or vim.api.nvim_get_current_buf())
end

local function split_lines(text)
  local lines = vim.split(text or "", "\n", { plain = true })
  if #lines == 0 then
    return { "" }
  end
  return lines
end

---@param state table
---@param target_win integer
local function apply_saved_completion(state, target_win)
  local item = state.completion_item
  if not item then
    return false
  end

  local line_nr = state.source_cursor[1]
  local cursor_col = state.source_cursor[2]
  local line_text = vim.api.nvim_buf_get_lines(state.source_buf, line_nr - 1, line_nr, false)[1] or ""
  local line_len = #line_text

  local range = item.range or {}
  local start_offset = range.startOffset or 0
  local end_offset = range.endOffset or start_offset

  -- Codeium offsets are relative to the suggestion anchor (cursor at open time)
  local start_col = math.max(cursor_col + start_offset, 0)
  local end_col = math.max(cursor_col + end_offset, start_col)
  start_col = math.min(start_col, line_len)
  end_col = math.min(end_col, line_len)

  local suffix = item.suffix or {}
  local text = (state.saved_text or "") .. (suffix.text or "")
  if text == "" then
    return false
  end

  local insert_lines = split_lines(text)
  vim.api.nvim_buf_set_text(state.source_buf, line_nr - 1, start_col, line_nr - 1, end_col, insert_lines)

  local end_line = line_nr + #insert_lines - 1
  local end_line_col = (#insert_lines == 1) and (start_col + #insert_lines[1]) or #insert_lines[#insert_lines]
  local delta = suffix.deltaCursorOffset or 0
  local final_col = math.max(end_line_col + delta, 0)

  local final_line_text = vim.api.nvim_buf_get_lines(state.source_buf, end_line - 1, end_line, false)[1] or ""
  final_col = math.min(final_col, #final_line_text)
  vim.api.nvim_win_set_cursor(target_win, { end_line, final_col })

  local ok, codeium = pcall(require, "codeium")
  if ok and codeium.s and item.completion and item.completion.completionId then
    pcall(codeium.s.accept_completion, codeium.s, item.completion.completionId)
  end

  return true
end

local function open_codeium_suggestion_editor()
  local ok, vt = pcall(require, "codeium.virtual_text")
  if not ok or not codeium_enabled() then
    vim.api.nvim_feedkeys(vim.keycode("<C-p>"), "n", false)
    return
  end

  local item = vt.get_current_completion_item()
  local text = item and item.completion and item.completion.text or ""
  if text == "" then
    vim.api.nvim_feedkeys(vim.keycode("<C-p>"), "n", false)
    return
  end

  local src_win = vim.api.nvim_get_current_win()
  local src_buf = vim.api.nvim_get_current_buf()
  local src_cursor = vim.api.nvim_win_get_cursor(src_win)

  local state = {
    source_win = src_win,
    source_buf = src_buf,
    source_cursor = src_cursor,
    source_insert = vim.api.nvim_get_mode().mode:match("^[iR]") ~= nil,
    completion_item = item,
    saved_text = text,
    applied = false,
  }

  vt.clear()

  local buf = vim.api.nvim_create_buf(false, true)
  local lines = split_lines(text)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].buftype = "acwrite"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.api.nvim_buf_set_name(buf, ("codeium://suggestion/%d"):format(buf))
  vim.bo[buf].filetype = vim.bo[src_buf].filetype
  vim.bo[buf].modified = false

  local width = math.max(math.floor(vim.o.columns * 0.5), 60)
  local height = math.max(math.min(#lines + 2, math.floor(vim.o.lines * 0.4)), 6)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = math.min(width, vim.o.columns - 4),
    height = math.min(height, vim.o.lines - 4),
    row = math.max(math.floor((vim.o.lines - height) / 2), 0),
    col = math.max(math.floor((vim.o.columns - width) / 2), 0),
    border = "rounded",
    style = "minimal",
    title = " Codeium Suggestion ",
    title_pos = "center",
  })

  local function apply_result()
    if state.applied then
      return
    end
    state.applied = true

    if not vim.api.nvim_buf_is_valid(state.source_buf) then
      return
    end

    local target_win = vim.api.nvim_win_is_valid(state.source_win) and state.source_win or nil
    if not target_win then
      for _, w in ipairs(vim.api.nvim_list_wins()) do
        if vim.api.nvim_win_get_buf(w) == state.source_buf then
          target_win = w
          break
        end
      end
    end
    if not target_win then
      return
    end

    vim.api.nvim_set_current_win(target_win)
    vim.api.nvim_win_set_cursor(target_win, state.source_cursor)

    local ok_apply = apply_saved_completion(state, target_win)
    if not ok_apply then
      local line = state.source_cursor[1]
      local col = state.source_cursor[2]
      local insert_lines = split_lines(state.saved_text)
      vim.api.nvim_buf_set_text(state.source_buf, line - 1, col, line - 1, col, insert_lines)
      local end_line = line + #insert_lines - 1
      local end_col = (#insert_lines == 1) and (col + #insert_lines[1]) or #insert_lines[#insert_lines]
      vim.api.nvim_win_set_cursor(target_win, { end_line, end_col })
    end

    if state.source_insert then
      vim.cmd("startinsert")
    end

    schedule_next_suggestion(state.source_buf, 90)
  end

  vim.api.nvim_create_autocmd("BufWriteCmd", {
    buffer = buf,
    callback = function()
      state.saved_text = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
      vim.bo[buf].modified = false
    end,
  })

  vim.api.nvim_create_autocmd("WinClosed", {
    once = true,
    callback = function(args)
      if tonumber(args.match) ~= win then
        return
      end
      vim.schedule(apply_result)
    end,
  })

  vim.api.nvim_win_set_cursor(win, { 1, 0 })
  vim.bo[buf].modified = false
end

return {
  {
    "Exafunction/codeium.nvim",
    init = function()
      local group = vim.api.nvim_create_augroup("CodeiumNewlineComplete", { clear = true })

      local function set_codeium_hl()
        vim.api.nvim_set_hl(0, "CodeiumSuggestion", {
          fg = "#71a7b1",
          italic = true,
        })
      end

      vim.api.nvim_create_autocmd({ "VimEnter", "ColorScheme" }, {
        group = group,
        callback = set_codeium_hl,
      })

      set_codeium_hl()

      vim.api.nvim_create_autocmd("InsertEnter", {
        group = group,
        callback = function(args)
          vim.b[args.buf].codeium_prev_line_count = vim.api.nvim_buf_line_count(args.buf)
        end,
      })

      vim.api.nvim_create_autocmd("TextChangedI", {
        group = group,
        callback = function(args)
          local prev = vim.b[args.buf].codeium_prev_line_count or vim.api.nvim_buf_line_count(args.buf)
          local current = vim.api.nvim_buf_line_count(args.buf)
          vim.b[args.buf].codeium_prev_line_count = current

          if current > prev then
            schedule_next_suggestion(args.buf, 110)
          end
        end,
      })
    end,
    opts = function(_, opts)
      -- Do not let LazyVim wire Codeium accept into <Tab> via cmp action hooks.
      if LazyVim and LazyVim.cmp and LazyVim.cmp.actions then
        LazyVim.cmp.actions.ai_accept = nil
      end

      opts.enable_cmp_source = false
      opts.virtual_text = vim.tbl_deep_extend("force", opts.virtual_text or {}, {
        enabled = true,
        default_filetype_enabled = true,
        manual = false,
        idle_delay = 75,
        map_keys = false,
        key_bindings = {
          accept = false,
          prev = false,
          next = false,
          accept_word = false,
          accept_line = false,
          clear = false,
        },
        filetypes = {
          snacks_picker_input = false,
          snacks_input = false,
          prompt = false,
          TelescopePrompt = false,
          lazy = false,
          mason = false,
          qf = false,
          help = false,
          netrw = false,
        },
      })
    end,
    keys = {
      {
        "<C-a>",
        function()
          return require("codeium.virtual_text").accept()
        end,
        mode = "i",
        expr = true,
        silent = true,
        desc = "Codeium accept",
      },
      {
        "<C-w>",
        function()
          return require("codeium.virtual_text").accept_next_word()
        end,
        mode = "i",
        expr = true,
        silent = true,
        desc = "Codeium accept word",
      },
      {
        "<C-l>",
        function()
          return require("codeium.virtual_text").accept_next_line()
        end,
        mode = "i",
        expr = true,
        silent = true,
        desc = "Codeium accept line",
      },
      {
        "<C-s>",
        function()
          local bufnr = vim.api.nvim_get_current_buf()
          local vt = require("codeium.virtual_text")

          if vt.get_current_completion_item() == nil then
            ensure_codeium_on_and_complete(bufnr)
            return ""
          end

          local keys = vt.accept_next_line() .. "<CR>"
          schedule_next_suggestion(bufnr, 110)
          return keys
        end,
        mode = "i",
        expr = true,
        silent = true,
        desc = "Codeium accept line + newline + next suggestion",
      },
      {
        "<C-b>",
        function()
          local codeium = require("codeium")
          local vt = require("codeium.virtual_text")
          codeium.toggle()
          if codeium_enabled() then
            vt.cycle_or_complete()
          else
            vt.clear()
          end
        end,
        mode = "i",
        silent = true,
        desc = "Codeium toggle",
      },
      {
        "<C-p>",
        open_codeium_suggestion_editor,
        mode = "i",
        silent = true,
        desc = "Codeium edit suggestion",
      },
      {
        "<C-}>",
        function()
          local vt = require("codeium.virtual_text")
          if not codeium_enabled() then
            ensure_codeium_on_and_complete()
            return
          end

          if vt.get_current_completion_item() == nil then
            vt.cycle_or_complete()
          else
            vt.cycle_completions(1)
          end
        end,
        mode = "i",
        silent = true,
        desc = "Codeium next suggestion",
      },
      {
        "<C-{>",
        function()
          local vt = require("codeium.virtual_text")
          if not codeium_enabled() then
            ensure_codeium_on_and_complete()
            return
          end

          if vt.get_current_completion_item() == nil then
            vt.cycle_or_complete()
          else
            vt.cycle_completions(-1)
          end
        end,
        mode = "i",
        silent = true,
        desc = "Codeium previous suggestion",
      },
    },
  },
}
