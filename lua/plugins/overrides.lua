return {
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "catppuccin-macchiato",
    },
  },

  {
    "catppuccin/nvim",
    opts = {
      flavour = "macchiato",
      background = { dark = "macchiato" },
      transparent_background = true,
      float = {
        transparent = true,
        solid = true,
      },
      default_integrations = true,
      auto_integrations = true,
    },
  },

  { "akinsho/bufferline.nvim", enabled = false },
  { "folke/flash.nvim", enabled = false },
  { "lewis6991/gitsigns.nvim", enabled = false },
  { "folke/tokyonight.nvim", enabled = false },
  { "folke/trouble.nvim", enabled = false },

  {
    "MagicDuck/grug-far.nvim",
    keys = {
      { "<leader>sr", false, mode = { "n", "x" } },
    },
  },

  {
    "folke/noice.nvim",
    opts = function(_, opts)
      opts.presets = opts.presets or {}
      opts.presets.lsp_doc_border = true

      opts.views = opts.views or {}
      opts.views.hover = vim.tbl_deep_extend("force", opts.views.hover or {}, {
        border = { style = "rounded" },
      })

      -- Hide all Codeium vim.notify messages in Noice (debug/info/warn/error)
      opts.routes = opts.routes or {}
      table.insert(opts.routes, 1, {
        filter = {
          event = "notify",
          cond = function(msg)
            return msg.opts and msg.opts.title == "Codeium"
          end,
        },
        opts = { skip = true },
      })
    end,
    keys = {
      { "<S-Enter>", false, mode = "c" },
      { "<C-f>", false, mode = { "i", "n", "s" } },
      { "<C-b>", false, mode = { "i", "n", "s" } },
      { "<leader>sn", false },
      { "<leader>snl", false },
      { "<leader>snh", false },
      { "<leader>sna", false },
      { "<leader>snd", false },
      { "<leader>snt", false },
    },
  },

  {
    "folke/persistence.nvim",
    keys = {
      { "<leader>qs", false },
      { "<leader>qS", false },
      { "<leader>ql", false },
      { "<leader>qd", false },
    },
  },

  {
    "nvim-mini/mini.ai",
    opts = function(_, opts)
      opts.custom_textobjects = opts.custom_textobjects or {}
      -- Use native Vim block behavior for braces (`i{` / `a{` / `i}` / `a}`)
      opts.custom_textobjects["{"] = false
      opts.custom_textobjects["}"] = false
    end,
  },

  {
    "folke/todo-comments.nvim",
    keys = {
      { "]t", false, mode = "n" },
      { "[t", false, mode = "n" },
      { "<leader>xt", false, mode = "n" },
      { "<leader>xT", false, mode = "n" },
      { "<leader>st", false, mode = "n" },
      { "<leader>sT", false, mode = "n" },
    },
  },

  {
    "stevearc/conform.nvim",
    keys = {
      { "<leader>cF", false, mode = { "n", "x" } },
    },
  },

  {
    "mason-org/mason.nvim",
    keys = {
      { "<leader>cm", false },
    },
  },

  {
    "folke/which-key.nvim",
    keys = {
      { "<C-w><space>", false },
    },
  },
}
