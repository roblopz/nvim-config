--[[ ============================== CONFIGS ============================== ]]

vim.opt.termguicolors = true
vim.g.mapleader = ','
vim.g.maplocalleader = ','
vim.opt.number = true
vim.opt.relativenumber = true
-- Enable mouse mode, can be useful for resizing splits for example!
vim.opt.mouse = 'a'
-- Don't show the mode, since it's already in the status line
vim.opt.showmode = false

-- Sync clipboard between OS and Neovim.
--  Schedule the setting after `UiEnter` because it can increase startup-time.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
-- vim.schedule(function()
--   vim.opt.clipboard = 'unnamedplus'
-- end)

-- Enable break indent
vim.opt.breakindent = true
-- Save undo history
vim.opt.undofile = true
-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = 'auto'
-- Decrease update time
vim.opt.updatetime = 250
-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true
-- Preview substitutions live, as you type!
vim.opt.inccommand = 'split'
-- Show which line your cursor is on
vim.opt.cursorline = true
-- Minimal number of screen lines to keep above and below the cursor.
vim.opt.scrolloff = 6
-- hsplit to top
vim.opt.splitbelow = false

-- Display certain whitespace characters in the editor.
vim.opt.list = true
vim.opt.listchars = { tab = '→·', trail = '·', nbsp = '␣' }
vim.opt.fillchars = { eob = ' ' }
-- What does <tab> mean? (false for actual \t, space otherwise)
vim.opt.expandtab = true
-- Auto indent and "<<|>>" use 2 spaces
vim.opt.shiftwidth = 2
-- When inserting tab, insert spaces (match shiftwidth value)
vim.opt.softtabstop = -1
-- Number of spaces we count for actual \t characters
vim.opt.tabstop = 8

-- Load configs in vim format
vim.cmd(string.format('source %s', vim.fn.stdpath 'config' .. '/config.vim'))

if vim.fn.getenv 'TERM_PROGRAM' == 'ghostty' then
  vim.opt.title = true
  vim.opt.titlestring = "%{fnamemodify(getcwd(), ':~')} - Nvim"
end

--[[ ============================= MAPPINGS ============================== ]]

-- Clear highlights on search when pressing <Esc> in normal mode
vim.keymap.set('n', '<Esc>', function()
  vim.cmd 'nohlsearch'
  return '<Esc>'
end, { desc = 'Clear search highlights', remap = true, expr = true })

-- W and WA
vim.keymap.set({ 'n', 'i' }, 'ã-Xss', '<cmd>w<CR>', { desc = 'Save file' })
vim.keymap.set({ 'n', 'i' }, 'ã-Xsa', '<cmd>wa<CR>', { desc = 'Save all files' })

-- Window moving & closing
vim.keymap.set({ 'n' }, '<C-c>', '<Cmd>close<CR>', { desc = 'Close window' })
vim.keymap.set({ 'n' }, '<M-S-Right>', '<C-w>l', { desc = 'Move to right window' })
vim.keymap.set({ 'n' }, '<M-S-Left>', '<C-w>h', { desc = 'Move to left window' })
vim.keymap.set({ 'n' }, '<M-S-Up>', '<C-w>k', { desc = 'Move to window above' })
vim.keymap.set({ 'n' }, '<M-S-Down>', '<C-w>j', { desc = 'Move to window below' })

-- Word navigation (macOS Option/Alt keys often send <M-f>/<M-b>)
vim.keymap.set({ 'n', 'x', 'o' }, '<M-Right>', 'w', { desc = 'Word forward' })
vim.keymap.set({ 'n', 'x', 'o' }, '<M-f>', 'w', { desc = 'Word forward' })
vim.keymap.set({ 'n', 'x', 'o' }, '<M-Left>', 'b', { desc = 'Word back' })
vim.keymap.set({ 'n', 'x', 'o' }, '<M-b>', 'b', { desc = 'Word back' })

-- Enter visual
vim.keymap.set({ 'n' }, '<S-Up>', '<S-v><Up>', { desc = 'Enter visual line mode up' })
vim.keymap.set({ 'n' }, '<S-Down>', '<S-v><Down>', { desc = 'Enter visual line mode down' })

-- Tabs
vim.keymap.set({ 'n' }, '<C-w>tt', '<Cmd>tabnew<CR>', { desc = 'New tab' })
vim.keymap.set({ 'n' }, '<C-w>tc', '<Cmd>tabclose<CR>', { desc = 'Close tab' })

-- Misc
vim.keymap.set('n', '<leader>o', function()
  return 'o<Esc>'
end, { desc = 'New line below - no insert', expr = true })

vim.keymap.set('n', '<leader>O', function()
  return 'O<Esc>'
end, { desc = 'New line above - no insert', expr = true })

--[[ ============================== LAZYVIM ============================== ]]

local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end

vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
  -- :help lazy.nvim-lazy.nvim-structuring-your-plugins
  { import = '_lazy' },
  -- Detect tabstop and shiftwidth automatically
  {
    'tpope/vim-sleuth',
  },
  -- Which key
  {
    'folke/which-key.nvim',
    event = 'VimEnter',
    config = function()
      require('which-key').setup()

      require('which-key').add {
        { 'gd', group = 'LSP [G]o' },
        { '<leader>t', group = 'NeoTree [T]oggle' },
        { '<leader>to', group = 'NeoTree Float' },
        { '<leader>f', group = '[F]ind', mode = { 'n', 'v' } },
        { '<leader>fl', group = '[L]sp' },
        { '<leader>s', group = '[S]pecial' },
        { '<leader>ss', group = '[S]cratch' },
        { '<leader>st', group = '[T]erminal' },
        { '<leader>sa', group = '[A]ction' },
        { '<leader>q', group = '[Q]uickfix' },
        { '<leader>a', group = '[AI]', mode = { 'n', 'v' } },
        { '<leader>am', group = '[AI] Model' },
        { '<leader>y', group = '[Y]ank' },
        { '<leader>h', group = '[H]ighlight' },
        { '<leader>hw', group = '[H]ighlight word' },
        { '<leader>hc', group = 'Clear [H]ighlight' },
        { '<C-w>o', group = '[W]indow [O]pen at' },
      }
    end,
  },
  -- Add lua types
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        -- Load luvit types when the `vim.uv` word is found
        { path = 'luvit-meta/library', words = { 'vim%.uv' } },
      },
    },
  },
  -- Add lya meta
  { 'Bilal2453/luvit-meta', lazy = true },
}, {
  ui = {
    icons = {
      cmd = '⌘',
      config = '🛠',
      event = '📅',
      ft = '📂',
      init = '⚙',
      keys = '🗝',
      plugin = '🔌',
      runtime = '💻',
      require = '🌙',
      source = '📄',
      start = '🚀',
      task = '📌',
      lazy = '💤 ',
    },
  },
})

vim.api.nvim_create_augroup('AutoAdjustResize', { clear = true })

vim.api.nvim_create_autocmd('VimResized', {
  group = 'AutoAdjustResize',
  callback = function()
    vim.cmd 'wincmd ='
  end,
})

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
