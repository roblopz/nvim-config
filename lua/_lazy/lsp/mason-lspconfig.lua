---@diagnostic disable: duplicate-set-field

return {
  'mason-org/mason-lspconfig.nvim',
  dependencies = {
    { 'mason-org/mason.nvim', opts = {} },
    'neovim/nvim-lspconfig',
  },
  config = function()
    require('mason-lspconfig').setup {
      ensure_installed = {},
      automatic_enable = true,
    }

    local orig_util_open_floating_preview = vim.lsp.util.open_floating_preview
    vim.lsp.util.open_floating_preview = function(contents, syntax, opts, ...)
      opts = opts or {}
      opts.border = opts.border or 'rounded'
      return orig_util_open_floating_preview(contents, syntax, opts, ...)
    end

    vim.api.nvim_set_hl(0, 'LspSignatureActiveParameter', { bg = '#3c474b' })

    -- Not managed by mason as we need these in venv
    vim.lsp.config('basedpyright', {
      settings = {
        pyright = {
          -- Using Ruff's import organizer
          disableOrganizeImports = true,
        },
        python = {
          analysis = {
            diagnosticMode = 'openFilesOnly',
            typeCheckingMode = 'basic',
            diagnosticSeverityOverrides = {
              reportUnusedImport = 'none',
              reportUnusedVariable = 'none',
              reportUnusedFunction = 'none',
              reportUnusedClass = 'none',
              reportUnusedParameter = 'none',
              reportUnusedExpression = 'none',
              reportUnusedCoroutine = 'none',
            },
          },
        },
        basedpyright = {
          -- Using Ruff's import organizer
          disableOrganizeImports = true,
          analysis = {
            diagnosticMode = 'openFilesOnly',
            typeCheckingMode = 'basic',
            diagnosticSeverityOverrides = {
              reportUnusedImport = 'none',
              reportUnusedVariable = 'none',
              reportUnusedFunction = 'none',
              reportUnusedClass = 'none',
              reportUnusedParameter = 'none',
              reportUnusedExpression = 'none',
              reportUnusedCoroutine = 'none',
            },
          },
        },
      },
    })

    vim.lsp.config('ruff', {
      cmd = { 'ruff', 'server' },
    })

    vim.lsp.config('lua_ls', {
      settings = {
        Lua = {
          runtime = {
            version = 'LuaJIT',
          },
          diagnostics = {
            globals = { 'vim' },
          },
          workspace = {
            library = {
              vim.env.VIMRUNTIME,
              '${3rd}/luv/library',
              vim.fn.stdpath 'config' .. '/lua',
            },
            checkThirdParty = false,
          },
          telemetry = {
            enable = false,
          },
        },
      },
    })

    vim.lsp.config('eslint', {
      before_init = function(_, config)
        -- Older flag, no longer needed and it breaks
        config.settings = config.settings or {}
        config.settings.experimental = config.settings.experimental or {}
        config.settings.experimental.useFlatConfig = false
      end,
    })

    vim.lsp.enable { 'basedpyright', 'ruff', 'lua_ls' }

    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('lsp-python-attach', { clear = true }),
      callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        -- Client is not nil and client.name is 'ruff'
        if client ~= nil and client.name == 'ruff' then
          -- Disable hover in favor of Pyright
          client.server_capabilities.hoverProvider = false
        end
      end,
      desc = 'LSP: Disable hover capability from Ruff',
    })
  end,
}
