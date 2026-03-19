return {
  "kylechui/nvim-surround",
  event = "VeryLazy",
  init = function()
    vim.g.nvim_surround_no_mappings = true
  end,
  keys = {
    {
      "ys",
      "<Plug>(nvim-surround-normal)",
      mode = "n",
      desc = "Surround by motion",
    },
    {
      "yS",
      "<Plug>(nvim-surround-normal-cur-line)",
      mode = "n",
      desc = "Surround current line on new lines",
    },
    {
      "S",
      "<Plug>(nvim-surround-visual)",
      mode = "x",
      desc = "Surround selection",
    },
    {
      "gS",
      "<Plug>(nvim-surround-visual-line)",
      mode = "x",
      desc = "Surround selection on new lines",
    },
    {
      "ds",
      "<Plug>(nvim-surround-delete)",
      mode = "n",
      desc = "Delete surrounding pair",
    },
    {
      "cs",
      "<Plug>(nvim-surround-change)",
      mode = "n",
      desc = "Change surrounding pair",
    },
  },
  opts = {
    surrounds = {
      ["j"] = {
        add = { "{/* ", " */}" },
      },
    },
  },
}

