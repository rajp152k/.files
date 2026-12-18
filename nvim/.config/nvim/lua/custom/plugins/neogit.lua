local function gh(repo)
  return 'https://github.com/' .. repo
end

vim.pack.add {
  { src = gh 'NeogitOrg/neogit', version = vim.version.range '*' },
  gh 'nvim-lua/plenary.nvim',
  gh 'nvim-tree/nvim-web-devicons',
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
  local view = diffview_lib.get_current_view()
  if not args or not view then return end

  local left, right = view.adapter:symmetric_diff_revs(args[1])
  if not left or not right then return end
  if left.commit == view.left.commit and right.commit == view.right.commit then return end
  view.left, view.right = left, right

  -- Diffview reuses entries for matching paths. Update those entries from
  -- the freshly computed ones before Diffview reconciles the file list.
  local async = require 'diffview.async'
  local get_updated_files = view.get_updated_files
  view.get_updated_files = async.wrap(function(self, callback)
    self.get_updated_files = get_updated_files
    local err, files = async.await(get_updated_files(self))
    async.await(async.scheduler())
    if not err then
      local updated = {}
      for _, entry in files:iter() do
        updated[entry.path] = entry
      end
      for _, entry in self.files:iter() do
        local fresh = updated[entry.path]
        if fresh and fresh.oldpath == entry.oldpath then
          entry.revs = fresh.revs
          for _, side in ipairs { 'a', 'b' } do
            local window, source = entry.layout[side], fresh.layout[side]
            if window and source then
              local file, replacement = window.file, source.file
              if file.rev.commit ~= replacement.rev.commit or file.nulled ~= replacement.nulled then
                file:dispose_buffer()
                file.rev = replacement.rev
                file.nulled = replacement.nulled
                file.binary = nil
              end
            end
          end
        end
      end
    end
    callback(err, files)
  end)
  view:update_files()
end

local refresh_pr_diff = { 'n', '<leader>dr', recompute_pr_diff, { desc = 'Recompute PR diff' } }
diffview.setup {
  keymaps = {
    view = {
      refresh_pr_diff,
      -- Revision buffers may have no Gitsigns attachment, and Markdown maps ]c.
      { 'n', ']h', function() vim.cmd.normal { vim.v.count1 .. ']c', bang = true } end, { desc = 'Jump to next diff hunk' } },
      { 'n', '[h', function() vim.cmd.normal { vim.v.count1 .. '[c', bang = true } end, { desc = 'Jump to previous diff hunk' } },
    },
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
