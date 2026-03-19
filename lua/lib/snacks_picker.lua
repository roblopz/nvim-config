local M = {}

local function is_window_buffer_item(item)
  return item
    and item.info
    and type(item.info.windows) == "table"
    and #item.info.windows > 0
end

local function is_hidden_buffer_item(item)
  return item
    and item.buf
    and vim.api.nvim_buf_is_valid(item.buf)
    and vim.bo[item.buf].buflisted
    and item.info
    and type(item.info.windows) == "table"
    and #item.info.windows == 0
end

function M.window_buffers(opts)
  Snacks.picker.buffers(vim.tbl_deep_extend("force", {
    title = "Pick Windows",
    transform = function(item)
      return is_window_buffer_item(item) and item or false
    end,
  }, opts or {}))
end

function M.hidden_buffers(opts)
  Snacks.picker.buffers(vim.tbl_deep_extend("force", {
    title = "Hidden Buffers",
    hidden = true,
    unloaded = false,
    current = false,
    focus = "input",
    win = {
      input = {
        keys = {
          ["dd"] = { "bufdelete", mode = { "n" }, desc = "Delete Buffer" },
        },
      },
      list = {
        keys = {
          ["dd"] = { "bufdelete", mode = { "n" }, desc = "Delete Buffer" },
        },
      },
    },
    on_show = function(picker)
      vim.schedule(function()
        if picker.closed then
          return
        end
        picker:focus("input", { show = true })
        picker.input:stopinsert()
      end)
    end,
    transform = function(item)
      return is_hidden_buffer_item(item) and item or false
    end,
  }, opts or {}))
end

function M.extend_picker(opts)
  local open_window = require("lib.open-window")

  local grep_sources = {
    grep = true,
    grep_buffers = true,
    grep_word = true,
  }

  local function is_grep_source(source)
    return source and grep_sources[source] == true
  end

  local function normalize_list(value)
    if type(value) == "string" then
      return value ~= "" and { value } or {}
    end

    if type(value) == "table" then
      local out = {}
      for _, item in ipairs(value) do
        if type(item) == "string" and item ~= "" then
          table.insert(out, item)
        end
      end
      return out
    end

    return {}
  end

  local function csv_to_list(input, normalize)
    local values = {}
    for part in string.gmatch(input or "", "([^,]+)") do
      local value = vim.trim(part)
      if normalize then
        value = normalize(value)
      end
      if value ~= "" then
        table.insert(values, value)
      end
    end
    return values
  end

  local function value_to_csv(value)
    if type(value) == "string" then
      return value
    end
    if type(value) == "table" and #value > 0 then
      return table.concat(value, ",")
    end
    return ""
  end

  local uv = vim.uv or vim.loop

  local function normalize_path(path)
    if not path or path == "" then
      return ""
    end
    if vim.fs and vim.fs.normalize then
      return vim.fs.normalize(path)
    end
    return vim.fn.fnamemodify(path, ":p")
  end

  local canonical_cache = {}

  local function canonical_path(path)
    local normalized = normalize_path(path)
    if normalized == "" then
      return ""
    end

    local cached = canonical_cache[normalized]
    if cached ~= nil then
      return cached
    end

    local real = uv and uv.fs_realpath(normalized) or nil
    local resolved = normalize_path(real or normalized)
    canonical_cache[normalized] = resolved
    return resolved
  end

  local function is_absolute_path(path)
    if vim.fs and vim.fs.isabs then
      return vim.fs.isabs(path)
    end
    return path:match("^/") ~= nil or path:match("^%a:[/\\]") ~= nil
  end

  local function get_open_buffer_files()
    local files = {}
    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
      if vim.bo[bufnr].buflisted and vim.bo[bufnr].buftype == "" then
        local name = canonical_path(vim.api.nvim_buf_get_name(bufnr))
        if name ~= "" then
          files[name] = true
        end
      end
    end
    return files
  end

  local function get_visible_window_buffer_files()
    local files = {}
    for _, winid in ipairs(vim.api.nvim_list_wins()) do
      local bufnr = vim.api.nvim_win_get_buf(winid)
      if vim.bo[bufnr].buflisted and vim.bo[bufnr].buftype == "" then
        local name = canonical_path(vim.api.nvim_buf_get_name(bufnr))
        if name ~= "" then
          files[name] = true
        end
      end
    end
    return files
  end

  local function refresh_buffer_scope_snapshots(picker)
    if picker.opts.buffers then
      picker.opts._open_buffer_files_snapshot = get_open_buffer_files()
    else
      picker.opts._open_buffer_files_snapshot = nil
    end

    if picker.opts.window_buffers then
      picker.opts._window_buffer_files_snapshot = get_visible_window_buffer_files()
    else
      picker.opts._window_buffer_files_snapshot = nil
    end
  end

  local function item_file_to_abs(item, fallback_cwd)
    local file = normalize_path(item and item.file or "")
    if file == "" then
      return ""
    end

    if is_absolute_path(file) then
      return canonical_path(file)
    end

    local cwd = normalize_path((item and item.cwd) or fallback_cwd or vim.fn.getcwd())
    if cwd == "" then
      return canonical_path(file)
    end
    return canonical_path(cwd .. "/" .. file)
  end

  local function set_filter_toggle_state(target, toggle_key, icon_prefix, values)
    local active = #values > 0

    target[toggle_key] = active
    target.toggles = target.toggles or {}

    local existing = target.toggles[toggle_key]
    local toggle = type(existing) == "table" and existing or {}
    toggle.icon = active and (icon_prefix .. " " .. table.concat(values, ",")) or icon_prefix
    toggle.enabled = active
    toggle.value = true

    target.toggles[toggle_key] = toggle
  end

  local function sync_filter_toggles(picker)
    local source = picker.opts.source
    local glob_values = normalize_list(picker.opts.glob)
    local ft_values = is_grep_source(source) and normalize_list(picker.opts._grep_exts) or normalize_list(picker.opts.ft)

    set_filter_toggle_state(picker.opts, "_glob_filter", "Glob:", glob_values)
    set_filter_toggle_state(picker.opts, "_ft_filter", "Ext:", ft_values)

    if picker.update_titles then
      picker:update_titles()
    end
  end

  local function apply_picker_filter(picker, option_key, values)
    picker.opts[option_key] = (#values > 0) and values or nil
    refresh_buffer_scope_snapshots(picker)
    sync_filter_toggles(picker)
    picker.list:set_target()
    picker:find()
  end

  local function prompt_list_filter(picker, option_key, prompt, normalize)
    vim.ui.input({
      prompt = prompt,
      default = value_to_csv(picker.opts[option_key]),
    }, function(input)
      if input == nil then
        return
      end

      apply_picker_filter(picker, option_key, csv_to_list(input, normalize))
    end)
  end

  ---@type snacks.picker.Action.spec
  local function set_picker_win(picker)
    local eligible_wins = open_window.get_eligible_pick_windows()
    if #eligible_wins <= 1 then
      return false
    end

    local hidden = false
    if picker.layout and not picker.layout.split then
      picker.layout:hide()
      hidden = true
    end

    local win = require("winpick").select({
      filter = open_window.default_win_pick_filter,
      prompt = "",
    })

    if not win then
      if hidden and picker.layout then
        picker.layout:unhide()
      end
      return true
    end

    picker.main = win

    if hidden and picker.layout then
      vim.defer_fn(function()
        if not picker.closed then
          picker.layout:unhide()
        end
      end, 100)
    end
  end

  opts.picker = opts.picker or {}
  opts.picker.actions = opts.picker.actions or {}
  opts.picker.actions.set_picker_win = set_picker_win
  opts.picker.actions.set_glob_filter = function(picker)
    vim.ui.input({
      prompt = "Glob(s): ",
      default = value_to_csv(picker.opts.glob),
    }, function(input)
      if input == nil then
        return
      end

      if is_grep_source(picker.opts.source) then
        picker.opts._grep_exts = nil
      end

      apply_picker_filter(picker, "glob", csv_to_list(input))
    end)
  end
  opts.picker.actions.set_ft_filter = function(picker)
    prompt_list_filter(picker, "ft", "Filetype(s): ", function(value)
      return value:gsub("^%.", "")
    end)
  end
  opts.picker.actions.set_grep_ft_filter = function(picker)
    vim.ui.input({
      prompt = "Filetype(s): ",
      default = value_to_csv(picker.opts._grep_exts),
    }, function(input)
      if input == nil then
        return
      end

      local exts = csv_to_list(input, function(value)
        return value:gsub("^%.", "")
      end)

      picker.opts._grep_exts = (#exts > 0) and exts or nil
      picker.opts.ft = nil

      local globs = vim.tbl_map(function(ext)
        return "*." .. ext
      end, exts)

      apply_picker_filter(picker, "glob", globs)
    end)
  end

  opts.picker.actions.focus_existing_or_confirm = function(picker, item, action)
    if vim.fn.mode():sub(1, 1) == "i" then
      vim.cmd.stopinsert()
      vim.schedule(function()
        opts.picker.actions.focus_existing_or_confirm(picker, item, action)
      end)
      return
    end

    local selected = picker:selected({ fallback = true })
    local target = selected[1]
    if not target then
      return
    end

    local target_path = Snacks.picker.util.path(target) or item_file_to_abs(target, picker.opts.cwd)
    target_path = canonical_path(target_path)

    local target_buf = target.buf
    if target_buf and target_buf > 0 and not vim.api.nvim_buf_is_valid(target_buf) then
      target_buf = nil
    end

    if not target_buf and target_path ~= "" then
      for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
        if canonical_path(vim.api.nvim_buf_get_name(bufnr)) == target_path then
          target_buf = bufnr
          break
        end
      end
    end

    ---@param winid integer
    local function window_matches(winid)
      if not vim.api.nvim_win_is_valid(winid) then
        return false
      end
      if vim.api.nvim_win_get_config(winid).relative ~= "" then
        return false
      end

      local wbuf = vim.api.nvim_win_get_buf(winid)
      if target_buf and wbuf == target_buf then
        return true
      end

      if target_path ~= "" then
        local wname = canonical_path(vim.api.nvim_buf_get_name(wbuf))
        return wname ~= "" and wname == target_path
      end

      return false
    end

    local current_tab = vim.api.nvim_get_current_tabpage()
    local target_win = nil

    for _, winid in ipairs(vim.api.nvim_tabpage_list_wins(current_tab)) do
      if window_matches(winid) then
        target_win = winid
        break
      end
    end

    if not target_win then
      for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
        if tab ~= current_tab then
          for _, winid in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
            if window_matches(winid) then
              target_win = winid
              break
            end
          end
        end
        if target_win then
          break
        end
      end
    end

    if not target_win then
      return Snacks.picker.actions.confirm(picker, item, action)
    end

    if picker.opts.jump.close then
      picker:close()
    else
      vim.api.nvim_set_current_win(picker.main)
    end

    vim.fn.win_gotoid(target_win)

    if target.pos and target.pos[1] and target.pos[1] > 0 then
      vim.api.nvim_win_set_cursor(target_win, { target.pos[1], target.pos[2] or 0 })
      vim.cmd("norm! zzzv")
    end
  end

  opts.picker.actions.toggle_open_buffers_only = function(picker)
    picker.opts.buffers = not picker.opts.buffers
    if picker.opts.buffers then
      picker.opts.window_buffers = false
    end
    refresh_buffer_scope_snapshots(picker)
    picker.list:set_target()
    picker:find()
    if picker.update_titles then
      picker:update_titles()
    end
  end

  opts.picker.actions.toggle_window_buffers_only = function(picker)
    picker.opts.window_buffers = not picker.opts.window_buffers
    if picker.opts.window_buffers then
      picker.opts.buffers = false
    end
    refresh_buffer_scope_snapshots(picker)
    picker.list:set_target()
    picker:find()
    if picker.update_titles then
      picker:update_titles()
    end
  end

  opts.picker.win = opts.picker.win or {}
  opts.picker.win.input = opts.picker.win.input or {}
  opts.picker.win.input.keys = opts.picker.win.input.keys or {}
  opts.picker.win.list = opts.picker.win.list or {}
  opts.picker.win.list.keys = opts.picker.win.list.keys or {}

  local open_keys = {
    ["<C-v>"] = { { "set_picker_win", "vsplit" }, mode = { "i", "n" }, desc = "Open in vsplit" },
    ["<C-x>"] = { { "set_picker_win", "split" }, mode = { "i", "n" }, desc = "Open in split" },
    ["<C-s>"] = { { "set_picker_win", "jump" }, mode = { "i", "n" }, desc = "Open in picked window" },
  }

  for lhs, rhs in pairs(open_keys) do
    opts.picker.win.input.keys[lhs] = rhs
    opts.picker.win.list.keys[lhs] = rhs
  end

  opts.picker.sources = opts.picker.sources or {}

  local function set_source_keys(source_name, keymaps)
    opts.picker.sources[source_name] = opts.picker.sources[source_name] or {}
    local source = opts.picker.sources[source_name]

    source.win = source.win or {}
    source.win.input = source.win.input or {}
    source.win.input.keys = source.win.input.keys or {}
    source.win.list = source.win.list or {}
    source.win.list.keys = source.win.list.keys or {}

    for lhs, rhs in pairs(keymaps) do
      source.win.input.keys[lhs] = rhs
      source.win.list.keys[lhs] = rhs
    end
  end

  local function add_source_filter_toggles(source_name)
    opts.picker.sources[source_name] = opts.picker.sources[source_name] or {}
    local source = opts.picker.sources[source_name]
    local previous_config = source.config

    source.toggles = source.toggles or {}
    source.toggles._glob_filter = source.toggles._glob_filter or { icon = "Glob:", enabled = false, value = true }
    source.toggles._ft_filter = source.toggles._ft_filter or { icon = "Ext:", enabled = false, value = true }
    if is_grep_source(source_name) then
      source.toggles.buffers = source.toggles.buffers or { icon = "Bufs", value = true }
      source.toggles.window_buffers = source.toggles.window_buffers or { icon = "WinBufs", value = true }
    end

    source.config = function(source_opts)
      if previous_config then
        source_opts = previous_config(source_opts) or source_opts
      end

      local glob_values = normalize_list(source_opts.glob)
      local ft_values = is_grep_source(source_name) and normalize_list(source_opts._grep_exts)
        or normalize_list(source_opts.ft)

      set_filter_toggle_state(source_opts, "_glob_filter", "Glob:", glob_values)
      set_filter_toggle_state(source_opts, "_ft_filter", "Ext:", ft_values)

      if is_grep_source(source_name) then
        source_opts.window_buffers = source_opts.window_buffers or false

        local previous_transform = source_opts.transform
        source_opts.transform = function(item, ctx)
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

          local picker_opts = (ctx and ctx.picker and ctx.picker.opts) or source_opts
          if not picker_opts.window_buffers then
            return item
          end

          local visible_files = picker_opts._window_buffer_files_snapshot or {}

          local file = item_file_to_abs(item, picker_opts.cwd)
          if file == "" or not visible_files[file] then
            return false
          end

          return item
        end
      elseif source_name == "files" then
        local previous_transform = source_opts.transform
        source_opts.transform = function(item, ctx)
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

          local picker_opts = (ctx and ctx.picker and ctx.picker.opts) or source_opts
          local globs = normalize_list(picker_opts.glob)
          if #globs == 0 then
            return item
          end

          local cache_key = table.concat(globs, "\n")
          if picker_opts._glob_matcher_key ~= cache_key then
            picker_opts._glob_matcher = require("snacks.picker.util").globber(globs)
            picker_opts._glob_matcher_key = cache_key
          end

          local matcher = picker_opts._glob_matcher
          local file = item and item.file or ""
          if file == "" or not matcher or not matcher(file) then
            return false
          end

          return item
        end
      end

      return source_opts
    end
  end

  local function add_lsp_workspace_buffers_toggle()
    opts.picker.sources.lsp_workspace_symbols = opts.picker.sources.lsp_workspace_symbols or {}
    local source = opts.picker.sources.lsp_workspace_symbols
    local previous_config = source.config

    source.toggles = source.toggles or {}
    source.toggles.buffers = source.toggles.buffers or { icon = "Bufs", value = true }
    source.toggles.window_buffers = source.toggles.window_buffers or { icon = "WinBufs", value = true }

    source.config = function(source_opts)
      if previous_config then
        source_opts = previous_config(source_opts) or source_opts
      end

      source_opts.buffers = source_opts.buffers or false
      source_opts.window_buffers = source_opts.window_buffers or false

      local previous_transform = source_opts.transform
      source_opts.transform = function(item, ctx)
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

        local picker_opts = (ctx and ctx.picker and ctx.picker.opts) or source_opts
        if not picker_opts.buffers and not picker_opts.window_buffers then
          return item
        end

        local file = item_file_to_abs(item, picker_opts.cwd)
        if file == "" then
          return false
        end

        local files = picker_opts.window_buffers and picker_opts._window_buffer_files_snapshot
          or picker_opts._open_buffer_files_snapshot
        files = files or {}

        if not files[file] then
          return false
        end

        return item
      end

      return source_opts
    end
  end

  -- File/folder-based picker filters
  set_source_keys("files", {
    ["<S-CR>"] = { "focus_existing_or_confirm", mode = { "i", "n" }, desc = "Focus existing window or open" },
    ["<S-Enter>"] = { "focus_existing_or_confirm", mode = { "i", "n" }, desc = "Focus existing window or open" },
    ["<M-g>"] = { "set_glob_filter", mode = { "i", "n" }, desc = "Filter by glob" },
    ["<M-f>"] = { "set_ft_filter", mode = { "i", "n" }, desc = "Filter by filetype" },
  })

  local grep_filter_keys = {
    ["<S-CR>"] = { "focus_existing_or_confirm", mode = { "i", "n" }, desc = "Focus existing window or open" },
    ["<S-Enter>"] = { "focus_existing_or_confirm", mode = { "i", "n" }, desc = "Focus existing window or open" },
    ["<M-g>"] = { "set_glob_filter", mode = { "i", "n" }, desc = "Filter by glob" },
    ["<M-f>"] = { "set_grep_ft_filter", mode = { "i", "n" }, desc = "Filter by filetype" },
    ["<M-b>"] = { "toggle_window_buffers_only", mode = { "i", "n" }, desc = "Toggle visible-window buffers only" },
    ["<M-B>"] = { "toggle_open_buffers_only", mode = { "i", "n" }, desc = "Toggle open buffers only" },
  }

  set_source_keys("grep", grep_filter_keys)
  set_source_keys("grep_buffers", grep_filter_keys)
  set_source_keys("grep_word", grep_filter_keys)
  set_source_keys("buffers", {
    ["<S-CR>"] = { "focus_existing_or_confirm", mode = { "i", "n" }, desc = "Focus existing window or open" },
    ["<S-Enter>"] = { "focus_existing_or_confirm", mode = { "i", "n" }, desc = "Focus existing window or open" },
  })
  set_source_keys("recent", {
    ["<S-CR>"] = { "focus_existing_or_confirm", mode = { "i", "n" }, desc = "Focus existing window or open" },
    ["<S-Enter>"] = { "focus_existing_or_confirm", mode = { "i", "n" }, desc = "Focus existing window or open" },
  })
  set_source_keys("lsp_workspace_symbols", {
    ["<S-CR>"] = { "focus_existing_or_confirm", mode = { "i", "n" }, desc = "Focus existing window or open" },
    ["<S-Enter>"] = { "focus_existing_or_confirm", mode = { "i", "n" }, desc = "Focus existing window or open" },
    ["<M-b>"] = { "toggle_window_buffers_only", mode = { "i", "n" }, desc = "Toggle visible-window buffers only" },
    ["<M-B>"] = { "toggle_open_buffers_only", mode = { "i", "n" }, desc = "Toggle open buffers only" },
  })

  add_source_filter_toggles("files")
  add_source_filter_toggles("grep")
  add_source_filter_toggles("grep_buffers")
  add_source_filter_toggles("grep_word")
  add_lsp_workspace_buffers_toggle()
end

return M
