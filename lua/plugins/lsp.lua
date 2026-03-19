local open_window = require("lib.open-window")

---@param col integer?
---@return integer
local function col0(col)
  return math.max((col or 1) - 1, 0)
end

---@param item vim.quickfix.entry
local function item_filename(item)
  if item.filename and item.filename ~= "" then
    return item.filename
  end
  if item.bufnr and item.bufnr > 0 then
    return vim.api.nvim_buf_get_name(item.bufnr)
  end
  return ""
end

---@param item vim.quickfix.entry
local function open_item_in_current_window(item)
  local filename = item_filename(item)
  if filename == "" then
    return
  end
  vim.cmd("edit " .. vim.fn.fnameescape(filename))
  vim.api.nvim_win_set_cursor(0, { item.lnum, col0(item.col) })
end

---@param item vim.quickfix.entry
local function open_item_in_floating_window(item)
  local filename = item_filename(item)
  if filename == "" then
    return
  end

  local bufnr = vim.fn.bufnr(filename, true)
  if not vim.api.nvim_buf_is_loaded(bufnr) then
    vim.fn.bufload(bufnr)
  end

  local editor_width = vim.o.columns
  local editor_height = vim.o.lines - vim.o.cmdheight

  local width = math.max(math.floor(editor_width * 0.6), 80)
  local height = math.max(math.floor(editor_height * 0.6), 20)

  width = math.min(width, math.max(editor_width - 4, 20))
  height = math.min(height, math.max(editor_height - 4, 8))

  local win = vim.api.nvim_open_win(bufnr, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.max(math.floor((editor_height - height) / 2), 0),
    col = math.max(math.floor((editor_width - width) / 2), 0),
    style = "minimal",
    border = "rounded",
  })

  vim.api.nvim_win_set_cursor(win, { item.lnum, col0(item.col) })
  vim.wo[win].number = true
  vim.wo[win].relativenumber = true
  vim.api.nvim_win_call(win, function()
    vim.cmd("normal! zz")
  end)
end

---@param item vim.quickfix.entry
---@param mode "g"|"v"|"x"|"s"|"p"
local function open_item(item, mode)
  if mode == "g" then
    open_item_in_current_window(item)
    return
  end

  if mode == "p" then
    open_item_in_floating_window(item)
    return
  end

  local filename = item_filename(item)
  if filename == "" then
    return
  end

  local open_mode = mode == "v" and "vsplit" or mode == "x" and "split" or "pick"
  open_window.open(filename, {
    mode = open_mode,
    on_open_set_cursor = { item.lnum, col0(item.col) },
  })
end

---@param results table<integer, {result?: lsp.Location|lsp.Location[]|lsp.LocationLink|lsp.LocationLink[]}>?
---@return vim.quickfix.entry[]
local function locations_to_qf_items(results)
  local items = {}

  for client_id, response in pairs(results or {}) do
    local result = response and response.result
    if result and not vim.tbl_isempty(result) then
      local client = vim.lsp.get_client_by_id(client_id)
      local offset_encoding = client and client.offset_encoding or "utf-16"
      local locations = vim.tbl_islist(result) and result or { result }
      vim.list_extend(items, vim.lsp.util.locations_to_items(locations, offset_encoding))
    end
  end

  return items
end

---@param method lsp.protocol.Method
---@param title string
---@param mode "g"|"v"|"x"|"s"|"p"
local function open_lsp_location(method, title, mode)
  local params = vim.lsp.util.make_position_params()
  vim.lsp.buf_request_all(0, method, params, function(results)
    local items = locations_to_qf_items(results)

    if #items == 0 then
      vim.notify("No locations found", vim.log.levels.INFO, { title = title })
      return
    end

    if #items > 1 then
      vim.fn.setqflist({}, " ", { title = title, items = items })
      Snacks.picker.qflist()
      return
    end

    open_item(items[1], mode)
  end)
end

---@param lhs string
---@param method lsp.protocol.Method
---@param title string
---@param mode "g"|"v"|"x"|"s"|"p"
---@param desc string
---@param has? string|string[]
---@return LazyKeysLspSpec
local function lsp_location_key(lhs, method, title, mode, desc, has)
  return {
    lhs,
    function()
      open_lsp_location(method, title, mode)
    end,
    desc = desc,
    has = has,
  }
end

---@param action lsp.Command|lsp.CodeAction
---@param client vim.lsp.Client
---@param bufnr integer
---@return boolean
local function apply_lsp_code_action(action, client, bufnr)
  if action.edit then
    vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
  end

  local cmd = action.command
  if cmd then
    local command = type(cmd) == "table" and cmd or action
    ---@cast command lsp.Command
    client:exec_cmd(command, { bufnr = bufnr })
  end

  return action.edit ~= nil or cmd ~= nil
end

local function eslint_fix_or_format()
  local bufnr = vim.api.nvim_get_current_buf()
  local eslint_clients = vim.lsp.get_clients({ bufnr = bufnr, name = "eslint" })

  if #eslint_clients == 0 then
    LazyVim.format({ force = true })
    return
  end

  for _, client in ipairs(eslint_clients) do
    local params = vim.lsp.util.make_range_params(vim.api.nvim_get_current_win(), client.offset_encoding)
    params.context = {
      only = { "source.fixAll.eslint" },
      diagnostics = {},
      triggerKind = vim.lsp.protocol.CodeActionTriggerKind.Invoked,
    }

    local response = client:request_sync("textDocument/codeAction", params, 2000, bufnr)
    local actions = (response and response.result) or {}

    for _, action in ipairs(actions) do
      local kind = action.kind or ""
      local cmd = action.command
      local command_name = type(cmd) == "table" and cmd.command or cmd
      local is_fix = kind == "source.fixAll.eslint" or vim.startswith(kind, "source.fixAll.eslint.")

      if is_fix or command_name == "eslint.applyAllFixes" then
        if apply_lsp_code_action(action, client, bufnr) then
          return
        end
      end
    end

    local ok = client:request_sync("workspace/executeCommand", {
      command = "eslint.applyAllFixes",
      arguments = {
        {
          uri = vim.uri_from_bufnr(bufnr),
          version = vim.lsp.util.buf_versions[bufnr],
        },
      },
    }, 2000, bufnr)

    if ok and not ok.err then
      return
    end
  end

  LazyVim.format({ force = true })
end

local function typescript_file_references()
  local bufnr = vim.api.nvim_get_current_buf()
  local client = vim.lsp.get_clients({ bufnr = bufnr, name = "vtsls" })[1]

  if not client then
    vim.notify("vtsls is not attached", vim.log.levels.WARN, { title = "TypeScript File References" })
    return
  end

  local response = client:request_sync("workspace/executeCommand", {
    command = "typescript.findAllFileReferences",
    arguments = { vim.uri_from_bufnr(bufnr) },
  }, 3000, bufnr)

  if not response or response.err then
    local message = response and response.err and response.err.message or "Failed to fetch file references"
    vim.notify(message, vim.log.levels.ERROR, { title = "TypeScript File References" })
    return
  end

  local locations = response.result or {}
  if vim.tbl_isempty(locations) then
    vim.notify("No file references found", vim.log.levels.INFO, { title = "TypeScript File References" })
    return
  end

  local items = vim.lsp.util.locations_to_items(locations, client.offset_encoding)
  vim.fn.setqflist({}, " ", { title = "TypeScript File References", items = items })
  Snacks.picker.qflist()
end

return {
  {
    "neovim/nvim-lspconfig",
    init = function()
      if not vim.g._lsp_rounded_border_patched then
        local orig = vim.lsp.util.open_floating_preview
        vim.lsp.util.open_floating_preview = function(contents, syntax, opts, ...)
          opts = opts or {}
          opts.border = opts.border or "rounded"
          return orig(contents, syntax, opts, ...)
        end

        vim.g._lsp_rounded_border_patched = true
      end
    end,
    opts = {
      servers = {
        ["*"] = {
          keys = {
            -- remove defaults we are remapping
            { "gd", false },
            { "gI", false },
            { "gy", false },
            { "gD", false },
            { "gr", false },
            { "gai", false },
            { "gao", false },
            { "<leader>ss", false },
            { "<leader>sS", false },
            { "<leader>cl", false },
            { "<leader>ca", false, mode = { "n", "x" } },
            { "<leader>cA", false },
            { "<leader>cr", false },
            { "<leader>cR", false },
            { "<leader>cc", false, mode = { "n", "x" } },
            { "<leader>cC", false },
            { "gK", false },
            { "<a-p>", false },
            { "<a-n>", false },

            -- keep custom reference nav only
            { "[[", false },
            { "]]", false },
            {
              "[[",
              function()
                Snacks.words.jump(-vim.v.count1, true)
              end,
              has = "documentHighlight",
              desc = "Prev Reference",
              enabled = function()
                return Snacks.words.is_enabled()
              end,
            },
            {
              "]]",
              function()
                Snacks.words.jump(vim.v.count1, true)
              end,
              has = "documentHighlight",
              desc = "Next Reference",
              enabled = function()
                return Snacks.words.is_enabled()
              end,
            },

            -- gd family: target + mode
            -- mode: g=jump, v=vsplit, x=split, s=pick window, p=preview float
            lsp_location_key("gddg", "textDocument/definition", "LSP Definitions", "g", "Goto Definition (jump)", "definition"),
            lsp_location_key("gddv", "textDocument/definition", "LSP Definitions", "v", "Goto Definition (vsplit)", "definition"),
            lsp_location_key("gddx", "textDocument/definition", "LSP Definitions", "x", "Goto Definition (split)", "definition"),
            lsp_location_key("gdds", "textDocument/definition", "LSP Definitions", "s", "Goto Definition (pick)", "definition"),
            lsp_location_key("gddp", "textDocument/definition", "LSP Definitions", "p", "Preview Definition", "definition"),

            lsp_location_key("gdig", "textDocument/implementation", "LSP Implementations", "g", "Goto Implementation (jump)", "implementation"),
            lsp_location_key("gdiv", "textDocument/implementation", "LSP Implementations", "v", "Goto Implementation (vsplit)", "implementation"),
            lsp_location_key("gdix", "textDocument/implementation", "LSP Implementations", "x", "Goto Implementation (split)", "implementation"),
            lsp_location_key("gdis", "textDocument/implementation", "LSP Implementations", "s", "Goto Implementation (pick)", "implementation"),
            lsp_location_key("gdip", "textDocument/implementation", "LSP Implementations", "p", "Preview Implementation", "implementation"),

            lsp_location_key("gdtg", "textDocument/typeDefinition", "LSP Type Definitions", "g", "Goto Type Definition (jump)", "typeDefinition"),
            lsp_location_key("gdtv", "textDocument/typeDefinition", "LSP Type Definitions", "v", "Goto Type Definition (vsplit)", "typeDefinition"),
            lsp_location_key("gdtx", "textDocument/typeDefinition", "LSP Type Definitions", "x", "Goto Type Definition (split)", "typeDefinition"),
            lsp_location_key("gdts", "textDocument/typeDefinition", "LSP Type Definitions", "s", "Goto Type Definition (pick)", "typeDefinition"),
            lsp_location_key("gdtp", "textDocument/typeDefinition", "LSP Type Definitions", "p", "Preview Type Definition", "typeDefinition"),

            lsp_location_key("gdDg", "textDocument/declaration", "LSP Declarations", "g", "Goto Declaration (jump)", "declaration"),
            lsp_location_key("gdDv", "textDocument/declaration", "LSP Declarations", "v", "Goto Declaration (vsplit)", "declaration"),
            lsp_location_key("gdDx", "textDocument/declaration", "LSP Declarations", "x", "Goto Declaration (split)", "declaration"),
            lsp_location_key("gdDs", "textDocument/declaration", "LSP Declarations", "s", "Goto Declaration (pick)", "declaration"),
            lsp_location_key("gdDp", "textDocument/declaration", "LSP Declarations", "p", "Preview Declaration", "declaration"),

            -- picker-based navigation
            {
              "grr",
              function()
                Snacks.picker.lsp_references({
                  jump = { tagstack = true, reuse_win = false },
                  auto_confirm = false,
                })
              end,
              nowait = true,
              desc = "References",
            },
            {
              "gri",
              function()
                Snacks.picker.lsp_incoming_calls()
              end,
              desc = "Calls Incoming",
              has = "callHierarchy/incomingCalls",
            },
            {
              "gro",
              function()
                Snacks.picker.lsp_outgoing_calls()
              end,
              desc = "Calls Outgoing",
              has = "callHierarchy/outgoingCalls",
            },

            -- finder mappings
            {
              "<leader>fs",
              function()
                Snacks.picker.lsp_symbols({ filter = LazyVim.config.kind_filter })
              end,
              desc = "LSP Symbols",
              has = "documentSymbol",
            },
            {
              "<leader>fS",
              function()
                Snacks.picker.lsp_workspace_symbols({ filter = LazyVim.config.kind_filter })
              end,
              desc = "LSP Workspace Symbols",
              has = "workspace/symbols",
            },
            {
              "<leader>fl",
              function()
                Snacks.picker.lsp_config()
              end,
              desc = "Lsp Info",
            },

            -- actions
            { "<leader>ca", vim.lsp.buf.code_action, desc = "Code Action", mode = { "n", "x" }, has = "codeAction" },
            { "<leader>cA", LazyVim.lsp.action.source, desc = "Source Action", has = "codeAction" },
            { "<leader>cr", vim.lsp.buf.rename, desc = "Rename", has = "rename" },
            {
              "<leader>cR",
              function()
                Snacks.rename.rename_file()
              end,
              desc = "Rename File",
              mode = { "n" },
              has = { "workspace/didRenameFiles", "workspace/willRenameFiles" },
            },
            {
              "ã-Xe",
              eslint_fix_or_format,
              mode = { "n", "x", "i" },
              desc = "ESLint Fix / Format",
            },

            -- other
            {
              "<C-k>",
              function()
                return vim.lsp.buf.signature_help()
              end,
              mode = "n",
              desc = "Signature Help",
              has = "signatureHelp",
            },
          },
        },
        vtsls = {
          settings = {
            vtsls = {
              autoUseWorkspaceTsdk = false,
            },
          },
          keys = {
            { "gD", false },
            { "gR", false },
            {
              "grR",
              typescript_file_references,
              desc = "File References",
            },
            {
              "<leader>co",
              LazyVim.lsp.action["source.organizeImports"],
              desc = "Organize Imports",
            },
            {
              "<leader>cM",
              LazyVim.lsp.action["source.addMissingImports.ts"],
              desc = "Add missing imports",
            },
            {
              "<leader>cu",
              LazyVim.lsp.action["source.removeUnused.ts"],
              desc = "Remove unused imports",
            },
            {
              "<leader>cD",
              LazyVim.lsp.action["source.fixAll.ts"],
              desc = "Fix all diagnostics",
            },
            {
              "<leader>cV",
              function()
                LazyVim.lsp.execute({
                  title = "Select TypeScript Version",
                  filter = "vtsls",
                  command = "typescript.selectTypeScriptVersion",
                })
              end,
              desc = "Select TS workspace version",
            },
          },
        },
      },
    },
  },
}
