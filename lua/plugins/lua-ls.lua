return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        lua_ls = {
          settings = {
            Lua = {
              diagnostics = {
                globals = { "vim", "LazyVim", "Snacks" },
              },
              workspace = {
                checkThirdParty = false,
                library = {
                  vim.fn.stdpath("data") .. "/lazy/snacks.nvim",
                  vim.fn.stdpath("data") .. "/lazy/LazyVim",
                },
              },
            },
          },
        },
      },
    },
  },
}
