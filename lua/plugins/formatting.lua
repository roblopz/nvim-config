return {
  {
    "stevearc/conform.nvim",
    keys = {
      {
        "ã-Xf",
        function()
          LazyVim.format({ force = true })
        end,
        mode = { "n", "x" },
        desc = "Format",
      },
    },
    opts = function(_, opts)
      opts.notify_on_error = true
      opts.formatters_by_ft = opts.formatters_by_ft or {}

      opts.formatters_by_ft.lua = { "stylua" }
      opts.formatters_by_ft.javascript = { "prettier" }
      opts.formatters_by_ft.typescript = { "prettier" }
      opts.formatters_by_ft.graphql = { "prettier" }
      opts.formatters_by_ft.typescriptreact = { "prettier" }
    end,
  },
}
