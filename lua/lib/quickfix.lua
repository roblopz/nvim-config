local M = {}

M._focus_restore_win = nil

local QFLIST_NAME_KEY = "snacks_qflist_name"

local function current_qflist_info()
  return vim.fn.getqflist({ title = 0, context = 0 })
end

local function current_qflist_name()
  local info = current_qflist_info()
  local ctx = type(info.context) == "table" and info.context or {}
  local name = ctx[QFLIST_NAME_KEY]
  if type(name) == "string" and vim.trim(name) ~= "" then
    return vim.trim(name)
  end
  return ""
end

local function set_current_qflist_name(name)
  local info = current_qflist_info()
  local ctx = type(info.context) == "table" and vim.deepcopy(info.context) or {}
  local trimmed = vim.trim(name or "")

  if trimmed == "" then
    ctx[QFLIST_NAME_KEY] = nil
  else
    ctx[QFLIST_NAME_KEY] = trimmed
  end

  vim.fn.setqflist({}, "a", {
    title = trimmed,
    context = ctx,
  })
end

local function apply_qflist_title_to_picker(picker)
  if not picker or picker.closed then
    return
  end
  local title = current_qflist_name()
  picker.opts.title = title
  picker.title = title
  if picker.update_titles then
    picker:update_titles()
  end
end

local function is_picker_window(picker, winid)
  if not picker or not winid then
    return false
  end

  local wins = {
    picker.input and picker.input.win and picker.input.win.win,
    picker.list and picker.list.win and picker.list.win.win,
    picker.preview and picker.preview.win and picker.preview.win.win,
  }

  for _, w in ipairs(wins) do
    if w and w == winid then
      return true
    end
  end

  return false
end

local function is_valid_focus_restore_window(winid, picker)
  if not winid or winid <= 0 or not vim.api.nvim_win_is_valid(winid) then
    return false
  end

  if vim.api.nvim_win_get_config(winid).relative ~= "" then
    return false
  end

  local info = vim.fn.getwininfo(winid)[1]
  if info and info.quickfix == 1 then
    return false
  end

  if is_picker_window(picker, winid) then
    return false
  end

  return true
end

local function set_focus_restore_window(winid, picker)
  if is_valid_focus_restore_window(winid, picker) then
    M._focus_restore_win = winid
  end
end

local function to_qf_entries(items, source)
  local snacks = require("snacks")
  local qf = {}
  local file_like_sources = {
    files = true,
    buffers = true,
    recent = true,
    explorer = true,
  }

  for _, item in ipairs(items or {}) do
    local filename = snacks.picker.util.path(item)
    local text = item.line or item.comment or item.label or item.name or item.detail or item.text
    local file_like = file_like_sources[source] == true
    local has_pos = item.pos and item.pos[1] and item.pos[1] > 0
    local no_pos = file_like and not has_pos

    if file_like and type(text) == "string" then
      if text == filename or text == item.file then
        text = nil
      end
    end

    qf[#qf + 1] = {
      filename = filename,
      bufnr = item.buf,
      lnum = has_pos and item.pos[1] or 0,
      col = has_pos and (item.pos[2] + 1) or 0,
      end_lnum = item.end_pos and item.end_pos[1] or nil,
      end_col = item.end_pos and item.end_pos[2] + 1 or nil,
      text = text,
      pattern = item.search,
      type = ({ "E", "W", "I", "N" })[item.severity],
      valid = true,
      user_data = no_pos and { no_pos = true } or nil,
    }
  end

  return qf
end

function M.close_native_quickfix_windows()
  for _, info in ipairs(vim.fn.getwininfo()) do
    if info.quickfix == 1 and info.loclist ~= 1 and vim.api.nvim_win_is_valid(info.winid) then
      pcall(vim.api.nvim_win_close, info.winid, true)
    end
  end
end

local function get_open_snacks_qflist_picker()
  local ok, snacks = pcall(require, "snacks")
  if not ok or not snacks.picker then
    return nil
  end

  local all = snacks.picker.get({ source = "qflist", tab = false })
  for _, p in ipairs(all) do
    if not p.closed and p:on_current_tab() then
      return p
    end
  end

  for _, p in ipairs(all) do
    if not p.closed then
      return p
    end
  end

  return nil
end

function M.close_snacks_qflist_pickers()
  local ok, snacks = pcall(require, "snacks")
  if not ok or not snacks.picker then
    return
  end

  for _, p in ipairs(snacks.picker.get({ source = "qflist", tab = false })) do
    p:close()
  end
end

function M.focus_restore_window(picker)
  local target = M._focus_restore_win
  if is_valid_focus_restore_window(target, picker) then
    vim.api.nvim_set_current_win(target)
    return
  end

  local main = picker and picker.main or nil
  if is_valid_focus_restore_window(main, picker) then
    vim.api.nvim_set_current_win(main)
    return
  end

  pcall(vim.cmd, "wincmd p")
end

local function focus_input_normal_mode(picker, restore_win)
  if not picker or picker.closed then
    return
  end

  set_focus_restore_window(restore_win or vim.api.nvim_get_current_win(), picker)
  apply_qflist_title_to_picker(picker)

  picker:focus("input", { show = true })
  vim.schedule(function()
    if not picker.closed then
      pcall(vim.cmd.stopinsert)
    end
  end)
end

function M.open_snacks_qflist(restore_win)
  local snacks = require("snacks")
  M.close_native_quickfix_windows()
  M.close_snacks_qflist_pickers()
  local picker = snacks.picker.qflist({ title = current_qflist_name() })
  focus_input_normal_mode(picker, restore_win)
end

function M.focus_or_open_snacks_qflist()
  M.close_native_quickfix_windows()

  local picker = get_open_snacks_qflist_picker()
  if picker then
    focus_input_normal_mode(picker)
    return
  end

  local snacks = require("snacks")
  local opened = snacks.picker.qflist({ title = current_qflist_name() })
  focus_input_normal_mode(opened)
end

function M.ensure_qflist_open_unfocused()
  M.close_native_quickfix_windows()

  local picker = get_open_snacks_qflist_picker()
  if picker and not picker.closed and picker:on_current_tab() then
    return picker
  end

  local current_win = vim.api.nvim_get_current_win()
  local snacks = require("snacks")
  local opened = snacks.picker.qflist({ enter = false, title = current_qflist_name() })

  if is_valid_focus_restore_window(current_win, opened) then
    pcall(vim.api.nvim_set_current_win, current_win)
  end

  return opened
end

function M.sort_quickfix_by_filename(ascending)
  local qf = vim.fn.getqflist()

  local function filename(item)
    if item.bufnr and item.bufnr > 0 then
      return vim.api.nvim_buf_get_name(item.bufnr)
    end
    return item.filename or ""
  end

  table.sort(qf, function(a, b)
    local fa, fb = filename(a), filename(b)
    if ascending then
      return fa < fb
    end
    return fa > fb
  end)

  vim.fn.setqflist({}, "r", { items = qf })
end

local function sync_qflist_picker_to_native_idx()
  local picker = get_open_snacks_qflist_picker()
  if not picker or picker.closed or not picker.list then
    return
  end

  local idx = vim.fn.getqflist({ idx = 0 }).idx or 1
  local count = picker.list:count()
  if count <= 0 then
    return
  end

  idx = math.max(1, math.min(idx, count))
  picker.list:view(idx, nil, true)
  if picker.layout and not picker.layout:is_hidden("preview") then
    picker:show_preview()
  end
end

local function sync_qflist_picker_from_native(opts)
  opts = opts or {}
  local picker = M.ensure_qflist_open_unfocused()
  if not picker or picker.closed then
    return
  end

  apply_qflist_title_to_picker(picker)

  if opts.refresh then
    picker:refresh()
  end

  sync_qflist_picker_to_native_idx()
end

local function run_qf_cmd(cmd)
  local ok = pcall(vim.cmd, "silent! " .. cmd)
  if not ok then
    return false
  end
  return true
end

function M.qf_next()
  if run_qf_cmd("cnext") then
    sync_qflist_picker_from_native()
  end
end

function M.qf_prev()
  if run_qf_cmd("cprev") then
    sync_qflist_picker_from_native()
  end
end

function M.qf_newer()
  if run_qf_cmd("cnewer") then
    sync_qflist_picker_from_native({ refresh = true })
  end
end

function M.qf_older()
  if run_qf_cmd("colder") then
    sync_qflist_picker_from_native({ refresh = true })
  end
end

function M.keys()
  return {
    {
      "]q",
      function()
        M.qf_next()
      end,
      desc = "qflist next",
    },
    {
      "[q",
      function()
        M.qf_prev()
      end,
      desc = "qflist prev",
    },
    {
      "]<",
      function()
        M.qf_newer()
      end,
      desc = "qflist newer",
    },
    {
      "[<",
      function()
        M.qf_older()
      end,
      desc = "qflist older",
    },
    {
      "<leader>qf",
      function()
        M.focus_or_open_snacks_qflist()
      end,
      desc = "qflist focus",
    },
    {
      "<leader>qc",
      function()
        vim.cmd("cclose")
        M.close_snacks_qflist_pickers()
      end,
      desc = "qflist close",
    },
    {
      "<leader>qq",
      function()
        if vim.fn.getqflist({ size = 0 }).size == 0 then
          vim.notify("Empty qflist", vim.log.levels.WARN)
          return
        end
        run_qf_cmd("cfirst")
        sync_qflist_picker_from_native()
      end,
      desc = "qflist open first",
    },
    {
      "<leader>qs",
      function()
        M.sort_quickfix_by_filename(false)
        sync_qflist_picker_from_native({ refresh = true })
      end,
      desc = "qflist sort by filename (descending)",
    },
    {
      "<leader>qS",
      function()
        M.sort_quickfix_by_filename(true)
        sync_qflist_picker_from_native({ refresh = true })
      end,
      desc = "qflist sort by filename (ascending)",
    },
  }
end

function M.extend_picker(opts)
  opts.picker = opts.picker or {}
  opts.picker.sources = opts.picker.sources or {}
  opts.picker.actions = opts.picker.actions or {}

  local function set_native_qf_style(source_name)
    opts.picker.sources[source_name] = vim.tbl_deep_extend("force", opts.picker.sources[source_name] or {}, {
      title = "",
      auto_close = false,
      focus = "input",
      jump = { close = false },
      layout = {
        preset = "ivy_split",
        preview = false,
        layout = {
          height = 0.2,
          title = " {title}",
        },
      },
    })
  end

  local function set_qflist_keys(source_name)
    opts.picker.sources[source_name] = opts.picker.sources[source_name] or {}
    local source = opts.picker.sources[source_name]

    source.win = source.win or {}
    source.win.input = source.win.input or {}
    source.win.input.keys = source.win.input.keys or {}
    source.win.list = source.win.list or {}
    source.win.list.keys = source.win.list.keys or {}

    source.win.input.keys["<C-p>"] = { "toggle_preview", mode = { "i", "n" }, desc = "Toggle Preview" }
    source.win.list.keys["<C-p>"] = { "toggle_preview", mode = { "n", "x" }, desc = "Toggle Preview" }
    source.win.input.keys["<M-r>"] = { "qflist_rename", mode = { "n" }, desc = "Name/Rename qflist" }
    source.win.list.keys["<M-r>"] = { "qflist_rename", mode = { "n", "x" }, desc = "Name/Rename qflist" }
    source.win.input.keys["<BS>"] = { "qflist_focus_prev", mode = { "n" }, desc = "Back to previous window" }
    source.win.input.keys["<M-J>"] = { "qflist_resize_taller", mode = { "n" }, desc = "Resize qflist taller" }
    source.win.input.keys["<M-K>"] = { "qflist_resize_shorter", mode = { "n" }, desc = "Resize qflist shorter" }
    source.win.list.keys["<M-J>"] = { "qflist_resize_taller", mode = { "n", "x" }, desc = "Resize qflist taller" }
    source.win.list.keys["<M-K>"] = { "qflist_resize_shorter", mode = { "n", "x" }, desc = "Resize qflist shorter" }
  end

  local function set_qflist_no_pos_transform(source_name)
    opts.picker.sources[source_name] = opts.picker.sources[source_name] or {}
    local source = opts.picker.sources[source_name]
    local previous_transform = source.transform

    source.transform = function(item, ctx)
      if previous_transform then
        local fn = type(previous_transform) == "string" and require("snacks.picker.transform")[previous_transform]
          or previous_transform
        if fn then
          local transformed = fn(item, ctx)
          if transformed == false then
            return false
          end
          if type(transformed) == "table" then
            item = transformed
          end
        end
      end

      if item and item.item and item.item.user_data and item.item.user_data.no_pos then
        item.pos = nil
        item.end_pos = nil
      end

      return item
    end
  end

  local function set_qflist_preview_aware_format()
    opts.picker.sources.qflist = opts.picker.sources.qflist or {}
    local source = opts.picker.sources.qflist

    if source._preview_aware_format_wrapped then
      return
    end

    local previous_format = source.format or "file"
    source._preview_aware_format_wrapped = true

    source.format = function(item, picker)
      local fmt = require("snacks.picker.format")
      local formatter = type(previous_format) == "string" and fmt[previous_format] or previous_format
      if type(formatter) ~= "function" then
        formatter = fmt.file
      end

      local preview_visible = picker and picker.layout and not picker.layout:is_hidden("preview")
      if not preview_visible then
        return formatter(item, picker)
      end

      local stripped = vim.deepcopy(item)
      stripped.line = nil
      stripped.positions = nil
      return formatter(stripped, picker)
    end
  end

  local function setup_qflist_input_normal_mode_autocmd()
    local group = vim.api.nvim_create_augroup("config_qflist_input_normal_mode", { clear = true })

    vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
      group = group,
      callback = function()
        local ok, snacks = pcall(require, "snacks")
        if not ok or not snacks.picker then
          return
        end

        local win = vim.api.nvim_get_current_win()
        for _, p in ipairs(snacks.picker.get({ source = "qflist", tab = false })) do
          if not p.closed and p.input and p.input.win and p.input.win.win == win then
            vim.schedule(function()
              if vim.api.nvim_win_is_valid(win) and vim.api.nvim_get_current_win() == win then
                pcall(vim.cmd.stopinsert)
              end
            end)
            return
          end
        end
      end,
    })
  end

  local function resize_qflist_from_list_win(picker, delta)
    local target = picker and picker.list and picker.list.win and picker.list.win.win or nil
    if not (target and vim.api.nvim_win_is_valid(target)) then
      target = vim.api.nvim_get_current_win()
    end

    local cmd = (delta >= 0) and ("resize +" .. delta) or ("resize " .. delta)
    vim.api.nvim_win_call(target, function()
      vim.cmd(cmd)
    end)
  end

  opts.picker.actions.qflist_rename = function(picker)
    vim.ui.input({
      prompt = "Qflist name: ",
      default = current_qflist_name(),
    }, function(input)
      if input == nil then
        return
      end

      set_current_qflist_name(input)
      apply_qflist_title_to_picker(picker)
      picker:refresh()
      sync_qflist_picker_to_native_idx()
    end)
  end

  opts.picker.actions.qflist_focus_prev = function(picker)
    M.focus_restore_window(picker)
  end

  opts.picker.actions.qflist_resize_taller = function(picker)
    resize_qflist_from_list_win(picker, 2)
  end

  opts.picker.actions.qflist_resize_shorter = function(picker)
    resize_qflist_from_list_win(picker, -2)
  end

  opts.picker.actions.qflist = function(picker)
    local source = picker.opts and picker.opts.source
    local restore_win = picker.main or vim.api.nvim_get_current_win()
    local sel = picker:selected()
    local items = #sel > 0 and sel or picker:items()
    local qf = to_qf_entries(items, source)

    local title = picker.opts and picker.opts.title or "Snacks Picker"
    local context = nil
    if source == "qflist" then
      title = ""
      context = {}
    end

    vim.fn.setqflist({}, " ", {
      title = title,
      context = context,
      items = qf,
    })

    if source == "qflist" then
      picker:refresh()
      apply_qflist_title_to_picker(picker)
      sync_qflist_picker_to_native_idx()
      return
    end

    picker:close()
    M.open_snacks_qflist(restore_win)
  end

  set_native_qf_style("qflist")
  set_native_qf_style("loclist")
  set_qflist_keys("qflist")
  set_qflist_no_pos_transform("qflist")
  set_qflist_preview_aware_format()
  setup_qflist_input_normal_mode_autocmd()
end

return M
