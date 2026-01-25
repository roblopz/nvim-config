local gen_tsx_prompt = [[
Generate a tsx component at @buffer, follow the below example (replace "Component" with the component name inferred from file name):
```
import Box from "@mui/material/Box";

export interface IComponentProps {}

export const Component: React.FC<IComponentProps> = () => {
  return (
    <Box>
      <h1>Component</h1>
      <span>Content</span>
    </Box>
  );
};
```
]]

return {
  'NickvanDyke/opencode.nvim',
  dependencies = { 'folke/snacks.nvim' },
  enabled = false,
  config = function()
    vim.opt.autoread = true

    ---@type opencode.Opts
    vim.g.opencode_opts = {
      on_send = function()
        pcall(require('opencode.terminal').show_if_exists)
      end,
      on_submit = function()
        pcall(require('opencode.terminal').show_if_exists)
      end,
      on_opencode_not_found = function()
        if require('opencode-sync.api').locating_opencode then
          return false
        end

        local ok, opened = pcall(require('opencode.terminal').open)
        if not ok then
          -- Discard error so users can safely exclude `snacks.nvim` dependency without overriding this function.
          -- Could incidentally hide an unexpected error in `snacks.terminal`, but seems unlikely.
          return false
        elseif not opened then
          -- `snacks.terminal` is available but failed to open, which we do want to know about.
          error('Failed to auto-open embedded opencode terminal', 0)
        end

        return true
      end,
      terminal = {
        cmd = 'opencode',
        auto_close = true,
        win = {
          position = 'right',
          enter = true,
          wo = {
            winbar = '',
          },
          bo = {
            filetype = 'opencode_terminal',
          },
        },
        env = {
          OPENCODE_THEME = 'system',
        },
      },
      prompts = {
        add_cursor = {
          description = 'Add cursor to prompt',
          prompt = '@cursor',
          opts = {
            append = true,
          },
        },
        new_react_component = {
          description = 'Generate React component',
          prompt = gen_tsx_prompt,
        },
        remove_file_unused_imports = {
          description = 'Remove unused imports',
          prompt = '@buffer: remove unused imports, ignore side-effect imports if any',
        },
      },
    }

    vim.keymap.set('n', '<leader>at', function()
      require('opencode').toggle()
      vim.cmd 'wincmd ='
    end, { desc = 'Toggle opencode terminal' })

    vim.keymap.set('n', '<leader>aa', function()
      require('opencode').ask()
    end, { desc = 'Ask opencode' })

    vim.keymap.set('n', '<leader>ab', function()
      require('opencode').prompt('@buffer', { append = true })
    end, { desc = 'Apend buffer to prompt' })

    vim.keymap.set('n', '<leader>ac', function()
      require('opencode').prompt('@cursor', { append = true })
    end, { desc = 'Apend cursor to prompt' })

    vim.keymap.set('v', '<leader>ai', function()
      require('opencode').ask '@selection: '
    end, { desc = 'Ask opencode about selection' })

    vim.keymap.set('v', '<leader>aa', function()
      require('opencode').prompt('@selection', { append = true })
    end, { desc = 'Append selection to prompt' })

    vim.keymap.set({ 'n', 'v' }, '<leader>as', function()
      require('opencode').select()
    end, { desc = 'Select opencode prompt' })
  end,
}
