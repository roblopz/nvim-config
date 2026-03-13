---@module 'snacks'

local function clean_deleted_buffer(path)
  local abs_path = vim.fn.fnamemodify(path, ':p')

  local function is_target_buf(buf, abs_path)
    if not vim.api.nvim_buf_is_valid(buf) then
      return false
    end

    local name = vim.api.nvim_buf_get_name(buf)
    if name == nil or name == '' then
      return false
    end

    return vim.fn.fnamemodify(name, ':p') == abs_path
  end

  -- 1) Close any windows (across all tabs) showing the buffer(s)
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
      local b = vim.api.nvim_win_get_buf(win)
      if is_target_buf(b, abs_path) then
        pcall(vim.api.nvim_win_close, win, true)
      end
    end
  end

  -- 2) Wipe matching buffers from the buffer list
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if is_target_buf(b, abs_path) then
      pcall(vim.api.nvim_buf_delete, b, { force = true })
    end
  end
end

---@param state neotree.StateWithTree
---@return NuiTree.Node
local function get_current_node(state)
  local node = state.tree:get_node()
  assert(node)
  return node
end

return {
  'nvim-neo-tree/neo-tree.nvim',
  branch = 'v3.x',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-tree/nvim-web-devicons',
    'MunifTanjim/nui.nvim',
    '3rd/image.nvim',
  },
  lazy = false,

  config = function()
    -- Just to load typings
    require 'nui.tree'

    require('neo-tree').setup {
      enable_git_status = false,
      enable_diagnostics = false,
      nesting_rules = {
        ['package.json'] = {
          pattern = '^package%.json$',
          files = { 'package-lock.json', 'yarn*' },
        },
        ['js-extended'] = {
          pattern = '(.+)%.js$',
          files = { '%1.js.map', '%1.min.js', '%1.d.ts' },
        },
        ['docker'] = {
          pattern = '^dockerfile$',
          ignore_case = true,
          files = { '.dockerignore', 'docker-compose.*', 'dockerfile*' },
        },
        ['tsconfig.json'] = {
          pattern = '^tsconfig%.json$',
          files = { 'tsconfig.*.json' },
        },
      },
      event_handlers = {
        {
          event = 'file_moved',
          handler = function(data)
            Snacks.rename.on_rename_file(data.source, data.destination)
          end,
        },
        {
          event = 'file_renamed',
          handler = function(data)
            Snacks.rename.on_rename_file(data.source, data.destination)
          end,
        },
      },
      window = {
        popup = {
          position = { row = 0, col = 0 },
          size = {
            width = 40,
            height = 0.6,
          },
        },
        mappings = {
          ['?'] = 'show_help',
          ['<'] = 'prev_source',
          ['>'] = 'next_source',
          ['C'] = 'close_node',
          ['zM'] = 'close_all_nodes',
          ['za'] = 'toggle_node',
          ['zc'] = 'close_all_subnodes',
          ['<cr>'] = 'open',
          ['<C-v>'] = 'vsplit',
          ['<C-x>'] = 'split',
          ['<C-s>'] = 'pick',
          ['P'] = { 'toggle_preview', config = { use_float = false } },
          ['<esc>'] = 'revert_preview',
          ['l'] = 'focus_preview',
          ['<C-b>'] = { 'scroll_preview', config = { direction = 10 } },
          ['<C-f>'] = { 'scroll_preview', config = { direction = -10 } },
          ['R'] = 'refresh',
          ['o'] = {
            'show_help',
            nowait = false,
            config = { title = 'Order by', prefix_key = 'o' },
          },
          ['oc'] = { 'order_by_created', nowait = false },
          ['od'] = { 'order_by_diagnostics', nowait = false },
          ['og'] = { 'order_by_git_status', nowait = false },
          ['om'] = { 'order_by_modified', nowait = false },
          ['on'] = { 'order_by_name', nowait = false },
          ['os'] = { 'order_by_size', nowait = false },
          ['ot'] = { 'order_by_type', nowait = false },
        },
      },
      commands = {
        ---@type neotree.TreeCommand
        vsplit = function(state)
          local node = get_current_node(state)
          local path = node:get_id()

          if path and node.type == 'file' then
            require('open-window').open(path, { mode = 'vsplit' })
          end
        end,
        ---@type neotree.TreeCommand
        split = function(state)
          local node = get_current_node(state)
          local path = node:get_id()

          if path and node.type == 'file' then
            require('open-window').open(path, { mode = 'split' })
          end
        end,
        ---@type neotree.TreeCommand
        pick = function(state)
          local node = get_current_node(state)
          local path = node:get_id()

          if path and node.type == 'file' then
            require('open-window').open(path, { mode = 'pick' })
          end
        end,
      },
      filesystem = {
        window = {
          mappings = {
            ['<bs>'] = 'navigate_up',
            ['.'] = 'set_root',
            ['/'] = 'fuzzy_finder',
            ['D'] = 'fuzzy_finder_directory',
            ['H'] = 'toggle_hidden',
            ['r'] = 'rename',
            ['a'] = 'add',
            ['d'] = 'delete',
            ['y'] = 'copy_to_clipboard',
            ['x'] = 'cut_to_clipboard',
            ['p'] = 'paste_from_clipboard',
            ['<C-o>'] = 'system_open',
            ['f'] = 'noop',
            ['ff'] = 'find_files_here',
            ['gg'] = 'grep_here',
          },
        },
        commands = {
          ---@type neotree.TreeCommand
          system_open = function(state)
            local node = get_current_node(state)
            local path = node:get_id()

            if node.type == 'file' then
              path = vim.fn.fnamemodify(path, ':h')
            end

            vim.notify(string.format('System opening %s', path))
            vim.fn.jobstart({ 'open', '-a', 'Finder', path }, { detach = true })
          end,

          ---@type neotree.TreeCommand
          delete = function(state)
            local inputs = require 'neo-tree.ui.inputs'
            local path = get_current_node(state).path
            local msg = 'Are you sure you want to trash ' .. path

            inputs.confirm(msg, function(confirmed)
              if not confirmed then
                return
              end

              vim.fn.system { 'trash', vim.fn.fnameescape(path) }
              clean_deleted_buffer(path)
              require('neo-tree.sources.manager').refresh(state.name)
            end)
          end,

          ---@type neotree.TreeCommand
          find_files_here = function(state)
            local node = get_current_node(state)

            ---@type 'file' | 'directory'
            local node_type = node.type

            if node_type ~= 'file' and node_type ~= 'directory' then
              vim.notify('Node is not a file or directory', vim.log.levels.DEBUG, { title = 'NeoTree' })
              return
            end

            local target_folder = node_type == 'directory' and node:get_id() or node:get_parent_id()
            if not target_folder then
              vim.notify('Unable to determine target folder', vim.log.levels.WARN, { title = 'NeoTree' })
              return
            end

            Snacks.picker.files {
              dirs = { target_folder },
            }
          end,

          ---@type neotree.TreeCommand
          grep_here = function(state)
            local node = get_current_node(state)

            ---@type 'file' | 'directory'
            local node_type = node.type

            if node_type ~= 'file' and node_type ~= 'directory' then
              vim.notify('Node is not a file or directory', vim.log.levels.DEBUG, { title = 'NeoTree' })
              return
            end

            local target_folder = node_type == 'directory' and node:get_id() or node:get_parent_id()
            if not target_folder then
              vim.notify('Unable to determine target folder', vim.log.levels.WARN, { title = 'NeoTree' })
              return
            end

            Snacks.picker.grep {
              dirs = { target_folder },
            }
          end,

          ---@type neotree.TreeCommandVisual
          delete_visual = function(state, selected_nodes)
            local inputs = require 'neo-tree.ui.inputs'
            local msg = 'Are you sure you want to trash ' .. #selected_nodes .. ' files?'

            inputs.confirm(msg, function(confirmed)
              if not confirmed then
                return
              end

              for _, node in ipairs(selected_nodes) do
                vim.fn.system { 'trash', vim.fn.fnameescape(node.path) }
                clean_deleted_buffer(node.path)
              end

              require('neo-tree.sources.manager').refresh(state.name)
            end)

            vim.schedule(function()
              vim.cmd 'startinsert'
            end)
          end,
        },
      },
    }

    -- Set all the above commented keys:
    vim.keymap.set('n', '<leader>tt', function()
      require('neo-tree.command').execute { action = 'show', toggle = true, position = 'left' }
    end, { desc = 'Toggle [T]ree' })

    vim.keymap.set('n', '<leader>tf', function()
      require('neo-tree.command').execute { action = 'focus', reveal = true, position = 'left' }
    end, { desc = 'Tree [F]ocus file' })

    vim.keymap.set('n', '<leader>,', function()
      require('neo-tree.command').execute { position = 'float', reveal = true }
    end, { desc = 'Float tree +focus file' })
  end,
}
