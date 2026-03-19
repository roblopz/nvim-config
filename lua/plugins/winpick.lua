return {
  {
    "gbrlsnchs/winpick.nvim",
    opts = function()
      local winpick = require("winpick")
      local open_window = require("lib.open-window")

      return {
        border = "rounded",
        filter = open_window.default_win_pick_filter,
        format_label = winpick.defaults.format_label,
        chars = nil,
        prompt = "",
      }
    end,
    config = function(_, opts)
      require("winpick").setup(opts)
    end,
  },
}
