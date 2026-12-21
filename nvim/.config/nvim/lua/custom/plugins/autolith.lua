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

local function open_autolith_session(target)
  local agentic = require('agentic')
  if target:sub(1, 1) == '@' then
    if vim.fn.executable('sbcl') == 0 then
      vim.notify('Opening Autolith handles requires sbcl on PATH.', vim.log.levels.ERROR)
      return
    end
    local resolver = vim.fs.joinpath(vim.fn.stdpath('config'), 'scripts', 'autolith-resolve.lisp')
    vim.system({ 'autolith', 'client', '--', 'sbcl', '--script', resolver, target }, { text = true, timeout = 5000 },
      vim.schedule_wrap(function(result)
        local id = vim.trim(result.stdout or '')
        if result.code == 0 and id:match('^%S+$') then
          agentic.restore_session_by_id(id)
        else
          vim.notify('Could not resolve Autolith handle ' .. target, vim.log.levels.WARN)
        end
      end))
  else
    -- Keep accepting both the displayed and canonical forms without a lookup.
    local digit = '[1-9A-HJ-NP-Za-km-z]'
    local id = target:gsub('^(' .. digit .. ')-(' .. digit:rep(6) .. ')$', '%1%2')
    agentic.restore_session_by_id(id)
  end
end
vim.keymap.set({ 'n', 'v' }, '<leader>an', function()
  vim.ui.select({ 'New session', 'Open existing session' }, { prompt = 'Autolith session:' }, function(choice)
    if choice == 'New session' then
      require('agentic').new_session()
    elseif choice == 'Open existing session' then
      vim.ui.input({ prompt = 'Autolith channel ID or @handle: ' }, function(input)
        local target = vim.trim(input or '')
        if target ~= '' then
          open_autolith_session(target)
        end
      end)
    end
  end)
end, { desc = 'New or open Autolith session' })

-- vim: ts=2 sts=2 sw=2 et
