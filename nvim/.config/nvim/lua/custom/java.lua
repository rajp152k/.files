-- Java project roots, isolated JDTLS indexes, and explicit project selection.
local M = {}
local overrides, slots = {}, {}
local uv = vim.uv
local function canonical(path)
  path = vim.fs.normalize(vim.fn.fnamemodify(path, ':p'))
  if path ~= '/' then path = path:gsub('/+$', '') end
  return uv.fs_realpath(path) or path
end
local function contains(dir, path)
  return dir == '/' or path == dir or path:sub(1, #dir + 1) == dir .. '/'
end

function M.root(bufnr)
  local file = vim.api.nvim_buf_get_name(bufnr or 0)
  if file == '' or vim.bo[bufnr or 0].buftype ~= '' or file:match('^%a[%w+.-]*://') then return nil end
  file = canonical(file)
  local selected
  for scope, root in pairs(overrides) do
    if contains(scope, file) and (not selected or #scope > #selected) then selected = scope end
  end
  if selected then return overrides[selected] end
  -- HCM's services depend on sibling source libraries. Import only backend,
  -- not the repository's large migration and journal archives.
  local hcm = canonical(vim.fn.expand '~/source/work/nil/clients/eGov/HCM/backend')
  if contains(hcm, file) then return hcm end
  -- Prefer the nearest independent build, but start Gradle at its settings file.
  local root = vim.fs.root(file, { 'pom.xml', 'settings.gradle', 'settings.gradle.kts', 'build.gradle', 'build.gradle.kts', 'build.xml' })
  if root and vim.fs.root(root, { 'pom.xml', 'build.xml' }) ~= root then
    root = vim.fs.root(root, { 'settings.gradle', 'settings.gradle.kts' }) or root
  end
  return root or vim.fs.root(file, { '.git' })
end

local function cache_base(root)
  root = canonical(root)
  local name = vim.fs.basename(root):gsub('[^%w_.-]', '_')
  return vim.fn.stdpath('cache') .. '/jdtls/projects/' .. name .. '-' .. vim.fn.sha256(root):sub(1, 16)
end

function M.data_dir(root)
  root = canonical(root)
  return slots[root] or cache_base(root) .. '/1'
end

-- Keep indexes between sessions, but give concurrent editors separate slots.
-- macOS supplies shlock (atomic PID claims) and lockf (held for the JVM lifetime).
local function native_locks()
  return vim.fn.executable('shlock') == 1 and vim.fn.executable('lockf') == 1
end
local function reserve(root)
  root = canonical(root)
  if slots[root] then return slots[root] end
  local base = cache_base(root)
  if not native_locks() then
    local dir = base .. '/session-' .. vim.fn.getpid()
    vim.fn.mkdir(dir, 'p')
    slots[root] = dir
    return dir
  end
  for i = 1, 32 do
    local dir = base .. '/' .. i
    vim.fn.mkdir(dir, 'p')
    local claim = vim.system({ 'shlock', '-p', tostring(vim.fn.getpid()), '-f', dir .. '/.nvim-owner' }):wait(1000)
    if claim.code == 0 then
      -- A JVM can briefly outlive its editor. Do not reuse its index in that interval.
      local free = vim.system({ 'lockf', '-ks', '-t', '0', dir .. '/.jvm-lock', 'true' }):wait(1000)
      if free.code == 0 then
        slots[root] = dir
        return dir
      end
    end
  end
  error('No free JDTLS index slot for ' .. root .. '. Close unused editors and inspect :LspStatus.')
end

function M.config()
  local settings = {
    java = {
      jdt = { ls = { androidSupport = { enabled = true } } },
      configuration = { updateBuildConfiguration = 'automatic' },
      import = {
        -- Legacy Gradle can require an older JDK than the JDTLS process.
        gradle = { enabled = true, java = { home = vim.env.JDTLS_GRADLE_JAVA_HOME } },
        maven = { enabled = true },
        exclusions = { '**/node_modules/**', '**/.git/**', '**/target/**', '**/verification/**' },
      },
      format = { enabled = false },
      signatureHelp = { enabled = true },
    },
  }
  return {
    root_dir = function(bufnr, on_dir)
      local root = M.root(bufnr)
      if root then on_dir(root) end
    end,
    cmd = function(dispatchers, config)
      local cmd = { 'jdtls', '-data', reserve(config.root_dir) }
      local lombok = vim.fn.stdpath('data') .. '/mason/packages/jdtls/lombok.jar'
      if vim.fn.filereadable(lombok) == 1 then table.insert(cmd, '--jvm-arg=-javaagent:' .. lombok) end
      for arg in (vim.env.JDTLS_JVM_ARGS or ''):gmatch('%S+') do table.insert(cmd, '--jvm-arg=' .. arg) end
      if native_locks() then
        local locked = { 'lockf', '-k', '-t', '0', M.data_dir(config.root_dir) .. '/.jvm-lock' }
        vim.list_extend(locked, cmd)
        cmd = locked
      end
      return vim.lsp.rpc.start(cmd, dispatchers, { cwd = config.root_dir, env = config.cmd_env, detached = false })
    end,
    -- Apply import settings before JDTLS starts its first Gradle sync.
    init_options = { settings = settings, extendedClientCapabilities = { classFileContentsSupport = true } },
    settings = settings,
    on_attach = function(client)
      client.server_capabilities.documentFormattingProvider = false
      client.server_capabilities.documentRangeFormattingProvider = false
    end,
  }
end

local function apply_project(path)
  local file = vim.api.nvim_buf_get_name(0)
  if path == 'auto' then
    overrides = {}
  else
    path = canonical(vim.fn.expand(path))
    if vim.fn.isdirectory(path) ~= 1 then
      vim.notify('Not a directory: ' .. path, vim.log.levels.ERROR)
      return
    end
    if file ~= '' and vim.bo.filetype == 'java' and not contains(path, canonical(file)) then
      vim.notify('Choose a Java project that contains the current file.', vim.log.levels.ERROR)
      return
    end
    for scope in pairs(overrides) do
      if contains(path, scope) then overrides[scope] = nil end
    end
    overrides[path] = path
  end
  -- A root change needs a new client. Stop only Java clients whose open files change roots.
  local restart = {}
  for _, client in ipairs(vim.lsp.get_clients({ name = 'jdtls' })) do
    for bufnr in pairs(client.attached_buffers) do
      local root = vim.api.nvim_buf_is_valid(bufnr) and M.root(bufnr)
      if root and root ~= client.root_dir then
        restart[client.id] = client
      end
    end
  end
  for _, client in pairs(restart) do client:stop() end
  local function attach()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == 'java' and M.root(buf) then
        vim.api.nvim_buf_call(buf, function()
          if vim.fn.exists('#nvim.lsp.enable#FileType') == 1 then
            vim.api.nvim_exec_autocmds('FileType', { group = 'nvim.lsp.enable', buffer = buf, modeline = false })
          end
        end)
      end
    end
  end
  local attempts = 0
  local function wait_for_stop()
    attempts = attempts + 1
    for _, client in pairs(restart) do
      if vim.lsp.get_client_by_id(client.id) then
        if attempts == 50 then client:stop(true) end
        if attempts < 100 then vim.defer_fn(wait_for_stop, 100) else vim.notify('Java did not exit. Inspect :LspStatus and :LspLog.', vim.log.levels.ERROR) end
        return
      end
    end
    attach()
  end
  wait_for_stop()
  vim.notify(path == 'auto' and 'Java project: configured defaults and build-root detection' or 'Java project: ' .. path)
end

function M.setup()
  vim.api.nvim_create_user_command('JavaProject', function(opts)
    if opts.args ~= '' then apply_project(opts.args); return end
    local file = vim.api.nvim_buf_get_name(0)
    local dirs = { 'auto' }
    if file ~= '' then
      local repo = vim.fs.root(file, { '.git' })
      local dir = vim.fs.dirname(canonical(file))
      while dir do
        if vim.fn.filereadable(dir .. '/pom.xml') == 1 or vim.fn.filereadable(dir .. '/build.gradle') == 1
          or vim.fn.filereadable(dir .. '/build.gradle.kts') == 1 or vim.fn.filereadable(dir .. '/settings.gradle.kts') == 1
          or vim.fn.filereadable(dir .. '/settings.gradle') == 1 or dir == repo or vim.fs.dirname(dir) == repo then table.insert(dirs, dir) end
        local parent = vim.fs.dirname(dir)
        if parent == dir then break end
        dir = parent
      end
    end
    vim.ui.select(dirs, { prompt = 'Java project (controls imports and cross-file navigation):' }, function(choice)
      if choice then apply_project(choice) end
    end)
  end, { nargs = '?', complete = 'dir', desc = 'Select Java import root; auto restores configured defaults', force = true })
  vim.api.nvim_create_user_command('JavaLog', function()
    local root = M.root(0)
    if not root then vim.notify('Open a Java project file first.', vim.log.levels.WARN); return end
    local log = M.data_dir(root) .. '/.metadata/.log'
    if vim.fn.filereadable(log) ~= 1 then vim.notify('No JDTLS log yet: ' .. log, vim.log.levels.WARN); return end
    vim.cmd('botright split ' .. vim.fn.fnameescape(log))
    vim.bo.readonly = true
  end, { desc = 'Open this Java project server log', force = true })
end

return M
