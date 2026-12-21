local function gh(repo) return 'https://github.com/' .. repo end

-- ACP chat UI. Agentic owns the Neovim surface; Autolith is the ACP server.
vim.pack.add { gh 'carlos-algms/agentic.nvim' }

require('agentic').setup {
  provider = 'autolith-acp',
  acp_providers = {
    ['autolith-acp'] = {
      name = 'Autolith',
      command = 'autolith',
      args = { '--permissions', 'full', 'acp' },
    },
  },
}

vim.keymap.set({ 'n', 'v' }, '<leader>aa', function()
  require('agentic').add_selection_or_file_to_context()
end, { desc = '[A]sk Autolith about selection or file' })

vim.keymap.set({ 'n', 'v' }, '<leader>ao', function()
  require('agentic').toggle()
end, { desc = 'Toggle Autolith chat' })

vim.keymap.set({ 'n', 'v' }, '<leader>an', function()
  vim.ui.select({ 'New session', 'Open existing session by ID' }, { prompt = 'Autolith session:' }, function(choice)
    if choice == 'New session' then
      require('agentic').new_session()
    elseif choice == 'Open existing session by ID' then
      -- Autolith supports session/load but does not advertise session/list.
      vim.ui.input({ prompt = 'Autolith channel ID (see autolith status): ' }, function(input)
        local id = vim.trim(input or '')
        -- Accept the display form used by `autolith status` and `autolith open`.
        local digit = '[1-9A-HJ-NP-Za-km-z]'
        id = id:gsub('^(' .. digit .. ')-(' .. digit:rep(6) .. ')$', '%1%2')
        if id ~= '' then
          require('agentic').restore_session_by_id(id)
        end
      end)
    end
  end)
end, { desc = 'New or open Autolith session' })

-- vim: ts=2 sts=2 sw=2 et
