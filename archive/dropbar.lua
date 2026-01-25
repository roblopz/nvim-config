local function get_menu_component(utils)
  local menu = utils.menu.get_current()
  if not menu then
    return
  end

  local cursor = vim.api.nvim_win_get_cursor(menu.win)
  return menu.entries[cursor[1]]:first_clickable(cursor[2]), menu
end

return {
  'Bekaboo/dropbar.nvim',
  dependencies = {
    'nvim-telescope/telescope-fzf-native.nvim',
    build = 'make',
  },
  config = function()
    local dropbar_api = require 'dropbar.api'
    local utils = require 'dropbar.utils'
    local open_win = require 'open-window'

    local function start_fuzzy()
      local menu = utils.menu.get_current()
      if not menu then
        return
      end
      menu:fuzzy_find_open()['<C-v>'] = function()
        open_win.open()
      end
    end

    local function menu_close_all(menu)
      menu = menu or utils.menu.get_current()
      if not menu then
        return
      end

      local current = menu
      while current do
        current:close()
        current = current.prev_menu
      end
    end

    local function menu_back()
      local menu = utils.menu.get_current()
      if not menu then
        return
      end

      local is_root = menu == menu:root()
      menu:close()

      if is_root then
        local bar = dropbar_api.get_dropbar(vim.api.nvim_win_get_buf(menu.prev_win), menu.prev_win)
        if not bar then
          return
        end

        local current_idx
        for idx, component in ipairs(bar.components) do
          if component.menu == menu then
            current_idx = idx
            break
          end
        end

        if current_idx == nil or current_idx == 0 then
          menu:root():toggle()
          return
        end

        vim.defer_fn(function()
          bar:pick(current_idx - 1)
        end, 100)
      end
    end

    local function make_menu_click(folder_only)
      return function()
        local component, menu = get_menu_component(utils)
        if not component or not menu then
          return
        end

        if not folder_only or #component.children > 0 then
          menu:click_on(component, nil, 1, 'l')
        end
      end
    end

    local function make_menu_component_open(mode)
      return function()
        local component, menu = get_menu_component(utils)
        if not component or not menu or not component.data or not component.data.path then
          return
        end

        menu_close_all(menu)
        open_win.open(component.data.path, { mode = mode })
      end
    end

    require('dropbar').setup {
      bar = {
        sources = function(buf, _)
          local sources = require 'dropbar.sources'
          if vim.bo[buf].ft == 'markdown' then
            return {
              sources.path,
              sources.markdown,
            }
          end
          if vim.bo[buf].buftype == 'terminal' then
            return {
              sources.terminal,
            }
          end
          return {
            sources.path,
          }
        end,
      },
      menu = {
        keymaps = {
          ['q'] = '',
          ['<Esc>'] = menu_close_all,
          ['<S-Tab>'] = menu_back,
          ['<Tab>'] = make_menu_click(true),
          ['<CR>'] = make_menu_click(false),
          ['f'] = start_fuzzy,
          ['<C-v>'] = make_menu_component_open 'vsplit',
          ['<C-x>'] = make_menu_component_open 'split',
          ['<C-s>'] = make_menu_component_open 'pick',
          ['P'] = function()
            local component, menu = get_menu_component(utils)
            if not component or not menu or not component.data or not component.data.path then
              return
            end

            Snacks.win {
              file = component.data.path,
              width = 0.4,
              height = 0.3,
              border = 'rounded',
              enter = false,
            }
          end,
        },
      },
    }

    vim.keymap.set('n', '<Leader>;', dropbar_api.pick, { desc = 'Pick symbols in winbar' })

    -- vim.keymap.set('n', '<Leader>,', function()
    --   local bar = utils.bar.get_current()
    --   if bar then
    --     local path = vim.api.nvim_buf_get_name(0)
    --     if not path or path == '' then
    --       return
    --     end
    --
    --     local target_idx = -1
    --     for idx, component in ipairs(bar.components) do
    --       if component.data.path == path then
    --         target_idx = idx
    --         break
    --       end
    --     end
    --
    --     if target_idx > 0 then
    --       bar:pick(target_idx)
    --     end
    --   end
    -- end, { desc = 'Pick from current file in winbar' })
  end,
}
