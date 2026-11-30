local function gh(repo)
  return 'https://github.com/' .. repo
end

vim.pack.add {
  { src = gh 'NeogitOrg/neogit', version = vim.version.range '*' },
  gh 'nvim-lua/plenary.nvim',
  gh 'sindrets/diffview.nvim',
}

require('neogit').setup {
  integrations = {
    diffview = true,
  },
}

local diffview = require 'diffview'
local diffview_lib = require 'diffview.lib'

local function open_pr_diff(args)
  diffview.open(args)
  if diffview_lib.get_current_view() then
    vim.t.pr_diff_args = args
  end
end

local function recompute_pr_diff()
  local args = vim.t.pr_diff_args
  if not args or not diffview_lib.get_current_view() then return end
  diffview.close()
  open_pr_diff(args)
end

local refresh_pr_diff = { 'n', '<leader>dr', recompute_pr_diff, { desc = 'Recompute PR diff' } }
diffview.setup {
  keymaps = {
    view = { refresh_pr_diff },
    file_panel = { refresh_pr_diff },
  },
}

vim.api.nvim_create_user_command('PrDiffOpen', function()
  local base = vim.env.NVIM_PRDIFF_BASE or 'origin/dev'
  open_pr_diff { base .. '...HEAD', '-C=' .. vim.fn.getcwd() }
end, {})

local function map(lhs, rhs, desc)
  if vim.fn.maparg(lhs, 'n') == '' then
    vim.keymap.set('n', lhs, rhs, { desc = desc })
  end
end

map('<leader>gg', '<Cmd>Neogit<CR>', '[G]it status')
map('<leader>gc', '<Cmd>Neogit commit<CR>', '[G]it [C]ommit')
map('<leader>gd', '<Cmd>Neogit diff<CR>', '[G]it [D]iff')
map('<leader>gl', '<Cmd>Neogit log<CR>', '[G]it [L]og')
map('<leader>gs', '<Cmd>Neogit stash<CR>', '[G]it [S]tash')

local ok, which_key = pcall(require, 'which-key')
if ok then
  which_key.add { { '<leader>g', group = '[G]it' } }
end

-- vim: ts=2 sts=2 sw=2 et
