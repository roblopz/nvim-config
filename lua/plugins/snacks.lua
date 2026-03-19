---@module 'snacks'

local picker_ext = require("lib.snacks_picker")
local quickfix = require("lib.quickfix")

-- Keep LazyVim picker backend registration explicit in this file
local picker = {
  name = "snacks",
  commands = {
    files = "files",
    live_grep = "grep",
    oldfiles = "recent",
  },
  ---@param source string
  ---@param opts? snacks.picker.Config
  open = function(source, opts)
    return Snacks.picker.pick(source, opts)
  end,
}

if not LazyVim.pick.register(picker) then
  return {}
end

local default_opts = {
  -- util.lua defaults
  bigfile = { enabled = true },
  quickfile = { enabled = true },
  terminal = {
    enabled = true,
  },

  -- ui.lua defaults
  indent = { enabled = true },
  input = { enabled = true },
  notifier = { enabled = true },
  scope = {},
  scroll = {},
  statuscolumn = { enabled = false },
  toggle = { map = LazyVim.safe_keymap_set },
  words = { enabled = true },

  -- snacks_explorer extra defaults (enabled by default in your setup)
  explorer = { enabled = true },

  -- snacks_picker extra defaults (enabled by default in your setup)
  picker = {
    enabled = true,
  },

  -- ui.lua dashboard + snacks_picker project button insertion
  dashboard = {
    enabled = true,
    preset = {
      pick = function(cmd, opts)
        return LazyVim.pick(cmd, opts)()
      end,
      header = [[
          ██╗      █████╗ ███████╗██╗   ██╗██╗   ██╗██╗███╗   ███╗          Z
          ██║     ██╔══██╗╚══███╔╝╚██╗ ██╔╝██║   ██║██║████╗ ████║      Z    
          ██║     ███████║  ███╔╝  ╚████╔╝ ██║   ██║██║██╔████╔██║   z       
          ██║     ██╔══██║ ███╔╝    ╚██╔╝  ╚██╗ ██╔╝██║██║╚██╔╝██║ z         
          ███████╗██║  ██║███████╗   ██║    ╚████╔╝ ██║██║ ╚═╝ ██║           
          ╚══════╝╚═╝  ╚═╝╚══════╝   ╚═╝     ╚═══╝  ╚═╝╚═╝     ╚═╝           
   ]],
      keys = {
        { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
        { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
        { icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
        { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
        {
          icon = " ",
          key = "c",
          desc = "Config",
          action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})",
        },
        { icon = " ", key = "s", desc = "Restore Session", section = "session" },
        { icon = " ", key = "x", desc = "Lazy Extras", action = ":LazyExtras" },
        { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
        { icon = " ", key = "q", desc = "Quit", action = ":qa" },
      },
    },
  },
}

return {
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      opts = vim.tbl_deep_extend("force", default_opts, opts or {})
      picker_ext.extend_picker(opts)
      quickfix.extend_picker(opts)
      return opts
    end,

    -- Combined Snacks-related defaults currently active in your setup
    -- (util + ui + snacks_explorer + snacks_picker + quickfix)
    keys = function()
      local keys = {
        -- snacks_explorer.lua
        {
          "<leader>fe",
          function()
            Snacks.explorer()
          end,
          desc = "Explorer Snacks (cwd)",
        },

        -- snacks_picker.lua
        {
          "<leader>fb",
          function()
            Snacks.picker.buffers()
          end,
          desc = "Buffers",
        },
        {
          "<leader>ff",
          function()
            Snacks.picker.files()
          end,
          desc = "Find Files",
        },
        {
          "<leader>fg",
          function()
            Snacks.picker.grep()
          end,
          desc = "Grep",
        },
        {
          "<leader>fo",
          function()
            Snacks.picker.recent({
              filter = {
                paths = {
                  [vim.fn.getcwd()] = true,
                },
              },
            })
          end,
          desc = "Recent (cwd)",
        },
        {
          "<leader>gg",
          function()
            Snacks.lazygit()
          end,
          desc = "Lazygit",
        },
        {
          "<leader>gl",
          function()
            Snacks.picker.git_log()
          end,
          desc = "Git Log",
        },
        {
          "<leader>gL",
          function()
            Snacks.picker.git_log_line()
          end,
          desc = "Git Log Line",
        },
        {
          "<leader>gf",
          function()
            Snacks.picker.git_log_file()
          end,
          desc = "Git Log File",
        },
        {
          "<leader>gb",
          function()
            Snacks.gitbrowse()
          end,
          desc = "Git Browse",
        },
        {
          "<leader>gd",
          function()
            Snacks.picker.git_diff()
          end,
          desc = "Git Diff (hunks)",
        },
        {
          "<leader>gD",
          function()
            Snacks.picker.git_diff({ base = "origin", group = true })
          end,
          desc = "Git Diff (origin)",
        },
        {
          "<leader>gs",
          function()
            Snacks.picker.git_status()
          end,
          desc = "Git Status",
        },
        {
          "<leader>gS",
          function()
            Snacks.picker.git_stash()
          end,
          desc = "Git Stash",
        },
        {
          "<leader>fps",
          function()
            Snacks.picker.lazy()
          end,
          desc = "Search for Plugin Spec",
        },
        {
          "<leader>fw",
          function()
            picker_ext.window_buffers()
          end,
          desc = "Pick Windows",
        },
        {
          "<leader>fW",
          function()
            Snacks.picker.grep_word()
          end,
          desc = "Visual selection or word",
          mode = { "n", "x" },
        },
        {
          "<leader>fh",
          function()
            picker_ext.hidden_buffers()
          end,
          desc = "Hidden Buffers",
        },
        {
          '<leader>f"',
          function()
            Snacks.picker.registers()
          end,
          desc = "Registers",
        },
        {
          "<leader>/",
          function()
            Snacks.picker.search_history()
          end,
          desc = "Search History",
        },
        {
          "<leader>fpc",
          function()
            Snacks.picker.command_history()
          end,
          desc = "Command History",
        },
        {
          "<leader>fpC",
          function()
            Snacks.picker.commands()
          end,
          desc = "Commands",
        },
        {
          "<leader>fD",
          function()
            Snacks.picker.diagnostics()
          end,
          desc = "Diagnostics",
        },
        {
          "<leader>fd",
          function()
            Snacks.picker.diagnostics_buffer()
          end,
          desc = "Buffer Diagnostics",
        },
        {
          "<leader>fph",
          function()
            Snacks.picker.highlights()
          end,
          desc = "Highlights",
        },
        {
          "<leader>fpi",
          function()
            Snacks.picker.icons()
          end,
          desc = "Icons",
        },
        {
          "<leader>fj",
          function()
            Snacks.picker.jumps()
          end,
          desc = "Jumps",
        },
        {
          "<leader>fpk",
          function()
            Snacks.picker.keymaps()
          end,
          desc = "Keymaps",
        },
        {
          "<leader>fm",
          function()
            Snacks.picker.marks()
          end,
          desc = "Marks",
        },
        {
          "<leader>fr",
          function()
            Snacks.picker.resume()
          end,
          desc = "Resume",
        },
        {
          "<leader>fu",
          function()
            Snacks.picker.undo()
          end,
          desc = "Undotree",
        },
        {
          "<leader>fpp",
          function()
            Snacks.picker.pickers()
          end,
          desc = "Pickers",
        },
      }

      vim.list_extend(keys, quickfix.keys())
      return keys
    end,
  },
}
