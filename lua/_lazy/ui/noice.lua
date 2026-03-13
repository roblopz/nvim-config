return {
  'folke/noice.nvim',
  dependencies = {
    'MunifTanjim/nui.nvim',
  },
  config = function()
    require('noice').setup {
      presets = {
        bottom_search = true, -- use a classic bottom cmdline for search
        command_palette = true, -- position the cmdline and popupmenu together
        long_message_to_split = false, -- long messages will be sent to a split
        inc_rename = false, -- enables an input dialog for inc-rename.nvim
        lsp_doc_border = true, -- add a border to hover docs and signature help
      },
      lsp = {
        progrss = { enabled = true },
        hover = { enabled = true },
        signature = { enabled = true },
        message = { enabled = true },
        override = {
          -- override the default lsp markdown formatter with Noice
          ['vim.lsp.util.convert_input_to_markdown_lines'] = true,
          -- override the lsp markdown formatter with Noice
          ['vim.lsp.util.stylize_markdown'] = true,
          -- override cmp documentation with Noice (needs the other options to work)
          ['cmp.entry.get_documentation'] = false,
        },
      },
      messages = { enabled = true },
      cmdline = { enabled = true },
      popupmenu = { enabled = false },
      notify = { enabled = true },
      routes = {
        {
          -- Don't show <1/x> found virtual text in search
          filter = { event = 'msg_show', kind = 'search_count' },
          opts = { skip = true },
        },
        {
          view = 'mini',
          filter = { event = 'msg_show', find = 'E486: Pattern not found' },
        },
        {
          filter = {
            event = 'notify',
            find = 'Neo%-tree',
          },
          view = 'mini',
        },
        {
          filter = {
            event = 'notify',
            find = 'completion request failed',
          },
          view = 'mini',
        },
        {
          filter = {
            event = 'msg_show',
            any = {
              { find = '%d+ fewer lines' },
              { find = '%d+ more lines' },
              { find = '%d+ lines yanked' },
            },
          },
          view = 'mini',
        },
        {
          filter = {
            any = {
              { find = 'Pick a window' },
              { find = 'Ignoring completion, line number is not the current line' },
            },
          },
          skip = true,
        },

        {
          filter = {
            event = 'notify',
            cond = function(message)
              return message.opts and message.opts.title == '🛠️ AI Builder'
            end,
          },
          view = 'mini',
        },
      },
    }
  end,
}
