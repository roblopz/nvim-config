return {
  {
    "saghen/blink.cmp",
    optional = true,
    opts = function(_, opts)
      opts.completion = opts.completion or {}
      opts.completion.list = opts.completion.list or {}
      opts.completion.list.selection = vim.tbl_deep_extend("force", opts.completion.list.selection or {}, {
        preselect = false,
        auto_insert = false,
      })

      opts.keymap = opts.keymap or {}
      opts.keymap["<Tab>"] = { "select_next", "fallback" }
      opts.keymap["<S-Tab>"] = { "select_prev", "fallback" }

      opts.sources = opts.sources or {}
      opts.sources.min_keyword_length = function(ctx)
        return ctx and ctx.mode == "cmdline" and 0 or 3
      end

      if type(opts.sources.compat) == "table" then
        opts.sources.compat = vim.tbl_filter(function(source)
          return source ~= "codeium"
        end, opts.sources.compat)
      end

      opts.sources.providers = opts.sources.providers or {}
      opts.sources.providers.codeium = nil

      -- Keep "abc"-style text suggestions useful and less noisy.
      -- 1) Hide LSP Text-kind items (old nvim-cmp behavior parity)
      -- 2) For buffer words, require >= 3 typed chars and strict case-sensitive prefix match
      do
        local lsp = opts.sources.providers.lsp or {}
        local prev_lsp_transform = lsp.transform_items
        lsp.transform_items = function(ctx, items)
          if prev_lsp_transform then
            items = prev_lsp_transform(ctx, items)
          end

          local text_kind = require("blink.cmp.types").CompletionItemKind.Text
          return vim.tbl_filter(function(item)
            return item.kind ~= text_kind
          end, items)
        end
        opts.sources.providers.lsp = lsp
      end

      do
        local buffer = opts.sources.providers.buffer or {}
        local prev_buffer_transform = buffer.transform_items

        buffer.min_keyword_length = function(ctx)
          return ctx and ctx.mode == "cmdline" and 0 or 3
        end
        buffer.max_items = 10
        buffer.transform_items = function(ctx, items)
          if prev_buffer_transform then
            items = prev_buffer_transform(ctx, items)
          end

          local query = (ctx and ctx.get_keyword and ctx.get_keyword()) or ""
          if query == "" then
            return items
          end

          return vim.tbl_filter(function(item)
            local text = item.filterText or item.insertText or item.label or ""
            return vim.startswith(text, query)
          end, items)
        end

        opts.sources.providers.buffer = buffer
      end
    end,
  },

  {
    "hrsh7th/nvim-cmp",
    optional = true,
    opts = function(_, opts)
      opts.sources = opts.sources or {}
      opts.sources = vim.tbl_filter(function(source)
        return source.name ~= "codeium"
      end, opts.sources)
    end,
  },
}
