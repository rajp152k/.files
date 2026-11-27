-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Let the built-in yank enter operator-pending mode before handling p.
vim.keymap.set('o', 'p', function()
  if vim.v.operator ~= 'y' then return 'p' end

  local path = vim.bo.buftype == '' and vim.fn.expand('%:p') or ''
  if path ~= '' then
    local register = vim.v.register
    vim.fn.setreg(register == '"' and '+' or register, path, 'v')
  end
  return '<Esc>'
end, { expr = true, desc = 'Yank absolute buffer path' })

-- Diagnostic Config & Keymaps
--  See `:help vim.diagnostic.Opts`
vim.diagnostic.config {
  update_in_insert = false,
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = { min = vim.diagnostic.severity.WARN } },

  -- Can switch between these as you prefer
  virtual_text = true, -- Text shows up at the end of the line
  virtual_lines = false, -- Text shows up underneath the line, with virtual lines

  -- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float {
        bufnr = bufnr,
        scope = 'cursor',
        focus = false,
      }
    end,
  },
}

vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Browse the current file's directory without changing the working directory.
vim.keymap.set('n', '<leader>e.', function()
  local directory = vim.bo.buftype == '' and vim.fn.expand('%:p:h') or vim.fn.getcwd()
  if directory == '' then directory = vim.fn.getcwd() end
  vim.cmd('Vexplore ' .. vim.fn.fnameescape(directory))
end, { desc = 'Explore current file directory in a vertical split' })

-- Edit this config file directly
vim.keymap.set('n', '<leader>ec', function()
  vim.cmd('edit ' .. vim.fn.stdpath 'config' .. '/init.lua')
end, { desc = '[E]dit [C]onfig' })

-- Reload core settings without running plugin setup again.
vim.keymap.set('n', '<leader>er', function()
  local ok, err = xpcall(function()
    for _, name in ipairs { 'options', 'keymaps' } do
      package.loaded[name] = nil
      require(name)
    end
  end, debug.traceback)
  if ok then
    vim.notify('Reloaded options and keymaps. Restart Neovim for plugin changes.')
  else
    vim.notify('Config reload failed; some changes may have applied:\n' .. err, vim.log.levels.ERROR)
  end
end, { desc = '[E]dit config: [R]eload options and keymaps' })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- TIP: Disable arrow keys in normal mode
-- vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
-- vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
-- vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
-- vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
--
--  See `:help wincmd` for a list of all window commands
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- NOTE: Some terminals have colliding keymaps or are not able to send distinct keycodes
-- vim.keymap.set("n", "<C-S-h>", "<C-w>H", { desc = "Move window to the left" })
-- vim.keymap.set("n", "<C-S-l>", "<C-w>L", { desc = "Move window to the right" })
-- vim.keymap.set("n", "<C-S-j>", "<C-w>J", { desc = "Move window to the lower" })
-- vim.keymap.set("n", "<C-S-k>", "<C-w>K", { desc = "Move window to the upper" })

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() vim.hl.on_yank() end,
})

-- vim: ts=2 sts=2 sw=2 et
