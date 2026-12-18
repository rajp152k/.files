-- Run: nvim --headless -u NONE -l tests/java-project.lua
vim.opt.rtp:prepend(vim.fn.getcwd())
vim.g.mapleader = ' '
local java = require 'custom.java'
if arg[1] == '--slot-worker' then
  vim.lsp.rpc.start = function() return {} end
  java.config().cmd({}, { root_dir = arg[2] })
  io.stdout:write(java.data_dir(arg[2]) .. '\n'); io.stdout:flush()
  vim.wait(1500)
  vim.cmd('qa!')
  return
end
local base = vim.fn.tempname()
for _, dir in ipairs { '/repo/.git', '/repo/one/service/src', '/repo/two/service/src' } do vim.fn.mkdir(base .. dir, 'p') end
for _, dir in ipairs { '/repo/one/service', '/repo/two/service' } do vim.fn.writefile({ '<project/>' }, base .. dir .. '/pom.xml') end
base = vim.uv.fs_realpath(base)
java.setup()
local file = base .. '/repo/one/service/src/Example.java'
vim.cmd.edit(file)
local service = base .. '/repo/one/service'
assert(java.root(0) == service, 'Use nearest Maven project, not repository')
local android = base .. '/repo/android'
vim.fn.mkdir(android .. '/app/src/main/java', 'p')
vim.fn.writefile({ "include ':app'" }, android .. '/settings.gradle')
vim.fn.writefile({}, android .. '/app/build.gradle')
vim.cmd.edit(android .. '/app/src/main/java/MainActivity.java')
assert(java.root(0) == android, 'Import the whole Android Gradle build, not just the app module')
vim.cmd.edit(file)
local a = java.data_dir(service)
local b = java.data_dir(base .. '/repo/two/service')
assert(a ~= b, 'Different paths with the same basename need separate indexes')
vim.cmd('JavaProject ' .. vim.fn.fnameescape(base .. '/repo'))
assert(java.root(0) == base .. '/repo')
vim.cmd('JavaProject ' .. vim.fn.fnameescape(service))
assert(java.root(0) == service)
vim.cmd('JavaProject ' .. vim.fn.fnameescape(base .. '/repo'))
assert(java.root(0) == base .. '/repo', 'A wider selection must replace nested selections')
vim.cmd('JavaProject auto')
assert(java.root(0) == service)
local config = java.config()
local found
config.root_dir(0, function(root) found = root end)
assert(found == service)
assert(config.settings.java.format.enabled == false)
local classfile = vim.api.nvim_create_buf(false, true)
vim.api.nvim_buf_set_name(classfile, 'jdt://contents/java.base/java.lang/String.class')
vim.bo[classfile].filetype = 'java'
assert(java.root(classfile) == nil, 'Dependency source buffers must not start a new project')
vim.api.nvim_buf_delete(classfile, { force = true })
local old_start = vim.lsp.rpc.start
local cache
vim.lsp.rpc.start = function(cmd)
  local start = cmd[1] == 'lockf' and 6 or 1
  assert(cmd[start] == 'jdtls' and cmd[start + 1] == '-data')
  cache = cmd[start + 2]
  assert(cache == java.data_dir(service))
  if cmd[1] == 'lockf' then assert(vim.fn.filereadable(cache .. '/.nvim-owner') == 1) end
  return {}
end
config.cmd({}, { root_dir = service })
config.cmd({}, { root_dir = service })
vim.lsp.rpc.start = old_start
local function worker()
  return vim.system({ vim.v.progpath, '--headless', '-u', 'NONE', '-i', 'NONE', '-l', 'tests/java-project.lua', '--slot-worker', service }, { text = true })
end
local first, second = worker(), worker()
local one, two = first:wait(10000), second:wait(10000)
assert(one.code == 0 and two.code == 0, (one.stderr or '') .. (two.stderr or ''))
assert(vim.trim(one.stdout) ~= vim.trim(two.stdout), 'Concurrent editors must not share an index')
if vim.fn.executable('shlock') == 1 and vim.fn.executable('lockf') == 1 then
  local reused = worker():wait(10000)
  assert(reused.code == 0 and (vim.trim(reused.stdout) == vim.trim(one.stdout) or vim.trim(reused.stdout) == vim.trim(two.stdout)), 'Reuse a finished editor index')
end
vim.fn.delete(base, 'rf')
vim.fn.delete(vim.fs.dirname(cache), 'rf')
print('PASS: Java build roots, project overrides, cache isolation and launch')
vim.cmd('qa!')
