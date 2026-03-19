vim.g.ai_cmp = false

-- LazyVim's SQL extra disables the built-in sqlcomplete autoload,
-- so also disable the default ftplugin SQL omni mappings (<Left>/<Right>, etc.)
-- that would otherwise call missing sqlcomplete#... functions.
vim.g.omni_sql_no_default_maps = 1

-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
