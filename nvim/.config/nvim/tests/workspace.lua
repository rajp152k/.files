-- Run: nvim --headless -u NONE -l tests/workspace.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())
vim.g.mapleader = ' '
local workspace = require 'custom.workspace'
workspace.setup()
workspace.setup()
assert(vim.fn.exists(':Workspace') == 2)
assert(vim.fn.maparg('<leader>px', 'n'):lower() == '<cmd>lsprestart<cr>')

local original_cwd = vim.fn.getcwd()
local temp = vim.fn.tempname()
vim.fn.mkdir(temp .. '/repo/.git', 'p')
vim.fn.mkdir(temp .. '/repo/service/src', 'p')
vim.fn.mkdir(temp .. '/repo/node_modules/hidden', 'p')
vim.fn.writefile({ '<project/>' }, temp .. '/repo/service/pom.xml')
vim.fn.writefile({ '{}' }, temp .. '/repo/node_modules/hidden/package.json')
vim.fn.writefile({ 'class Main {}' }, temp .. '/repo/service/src/Main.java')
vim.fn.mkdir(temp .. '/external/.git', 'p')
vim.fn.writefile({ '# External guide' }, temp .. '/external/guide.md')
vim.fn.mkdir(temp .. '/repo/archive/old', 'p')
vim.fn.writefile({ '<project/>' }, temp .. '/repo/archive/old/pom.xml')
local repo = vim.uv.fs_realpath(temp .. '/repo')
assert(workspace.set_directory(repo))
vim.cmd.edit(vim.fn.fnameescape(repo .. '/service/src/Main.java'))
vim.bo.filetype = 'java'
local lines = workspace.status_lines()
assert(table.concat(lines, '\n'):find('Filetype: java', 1, true))
assert(table.concat(lines, '\n'):find('No LSP client is attached.', 1, true))
workspace.status()
assert(vim.bo.buftype == 'nofile' and not vim.bo.modifiable)
vim.cmd.close()

local old_select = vim.ui.select
local selected
vim.ui.select = function(items) selected = items end
vim.cmd.edit(temp .. '/external/guide.md')
vim.cmd.Workspace(repo)
workspace.select()
assert(vim.wait(7000, function() return selected ~= nil end), 'picker did not finish')
local paths = {}
for _, item in ipairs(selected) do paths[item.path or 'input'] = true end
assert(paths[repo] and paths[repo .. '/service'] and paths.input)
assert(not paths[repo .. '/node_modules/hidden'])
assert(not paths[repo .. '/archive/old'])
vim.ui.select = old_select

-- Restart only clients attached to this buffer, never unrelated clients.
local old_clients = vim.lsp.get_clients
local restarted = false
vim.lsp.get_clients = function(filter)
  assert(filter.bufnr == 0)
  return { { _restart = function() restarted = true end } }
end
workspace.restart()
assert(restarted)
local progress = vim.ringbuf(5)
progress:push { value = { title = 'Importing Java', percentage = 25 } }
vim.lsp.get_clients = function()
  return { { name = 'jdtls', id = 1, initialized = true, config = { cmd = { 'java' } }, progress = progress } }
end
assert(table.concat(workspace.status_lines(), '\n'):find('Importing Java', 1, true))
assert(progress:peek() ~= nil, 'status must not consume live progress')
vim.lsp.get_clients = old_clients
vim.cmd.cd(vim.fn.fnameescape(original_cwd))
vim.fn.delete(temp, 'rf')
print('workspace checks passed: setup, cwd, project scan, excluded dependencies, read-only status, attached-client restart')
