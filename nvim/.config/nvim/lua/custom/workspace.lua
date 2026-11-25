-- Search cwd and per-file LSP roots are separate. Selecting a workspace only runs :cd.
local M = {}
local markers = { 'pom.xml', 'build.gradle', 'build.gradle.kts', 'settings.gradle', 'settings.gradle.kts', 'go.mod', 'go.work', 'pubspec.yaml', 'Cargo.toml', 'package.json', 'pyproject.toml', 'compile_commands.json' }
local scan_generation = 0
local selected_directory

local function notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO, { title = 'Workspace / LSP' })
end

local function directory(path)
  local expanded = vim.fs.normalize(vim.fn.fnamemodify(vim.fn.expand(path), ':p'))
  return (vim.uv.fs_realpath(expanded) or expanded):gsub('/+$', ''):gsub('^$', '/')
end

function M.set_directory(path)
  local target = directory(path)
  if vim.fn.isdirectory(target) ~= 1 then
    notify('Not a directory: ' .. target, vim.log.levels.ERROR)
    return false
  end
  vim.cmd.cd(vim.fn.fnameescape(target))
  selected_directory = target
  notify('Search cwd: ' .. target .. '\nLSP roots still follow each file. Use :JavaProject for a Java root override.')
  return true
end

local function context()
  local cwd = directory(vim.fn.getcwd())
  local file = vim.api.nvim_buf_get_name(0)
  local start = file ~= '' and vim.fs.dirname(file) or cwd
  local repo = selected_directory == cwd and vim.fs.root(cwd, '.git')
    or vim.fs.root(start, '.git') or vim.fs.root(cwd, '.git')
  return cwd, start, repo
end

-- Stream output and stop after 512 project roots or five seconds.
function M.select()
  scan_generation = scan_generation + 1
  local generation = scan_generation
  local cwd, start, repo = context()
  local root = selected_directory == cwd and cwd or repo or cwd
  local choices, seen = {}, {}
  local function add(path, label)
    path = directory(path)
    if not seen[path] then
      seen[path] = true
      choices[#choices + 1] = { path = path, label = label and (label .. ': ' .. path) or path }
    end
  end
  add(cwd, 'Current cwd')
  if repo then add(repo, 'Repository') end
  if vim.fn.isdirectory(start) == 1 then add(start, 'Current file directory') end
  local project = vim.fs.root(start, markers)
  if project then add(project, 'Current file project') end
  local function choose(note)
    if generation ~= scan_generation then return end
    table.sort(choices, function(a, b) return a.path < b.path end)
    choices[#choices + 1] = { label = 'Enter another directory…' }
    if note then notify(note, vim.log.levels.WARN) end
    vim.ui.select(choices, {
      prompt = 'Search workspace (LSP roots follow files):',
      format_item = function(item) return item.label end,
    }, function(item)
      if not item then return end
      if item.path then M.set_directory(item.path) else
        vim.ui.input({ prompt = 'Search directory: ', default = cwd .. '/', completion = 'dir' }, function(path)
          if path and path ~= '' then M.set_directory(path) end
        end)
      end
    end)
  end
  if vim.fn.executable('rg') ~= 1 then
    choose('rg is unavailable; showing current directories only.')
    return
  end
  local args = { 'rg', '--files', '--hidden', '--null', '--maxdepth', '12' }
  for _, name in ipairs(markers) do vim.list_extend(args, { '-g', name }) end
  for _, name in ipairs { '.git', 'node_modules', 'target', 'build', '.gradle', '.dart_tool', '.venv', 'vendor', 'deps', '.next', 'archive', 'archives', '.archive', '.archives' } do
    vim.list_extend(args, { '-g', '!**/' .. name .. '/**' })
  end
  local pending, count, limited, process = '', 0, false, nil
  local ok, err = pcall(function()
    process = vim.system(args, {
      cwd = root,
      timeout = 5000,
      stdout = function(_, data)
        if not data then return end
        pending = pending .. data
        while true do
          local pos = pending:find('\0', 1, true)
          if not pos then break end
          local path = pending:sub(1, pos - 1)
          pending = pending:sub(pos + 1)
          count = count + 1
          if count <= 512 then
            -- rg emits paths relative to its cwd.
            local absolute = vim.fs.joinpath(root, path)
            local parent = vim.fs.dirname(absolute)
            if not seen[parent] then
              seen[parent] = true
              choices[#choices + 1] = { path = parent, label = parent }
            end
          else
            limited = true
            if process then process:kill(15) end
            break
          end
        end
      end,
    }, function(result)
      vim.schedule(function()
        local note
        if limited or result.code == 124 then note = 'Project scan limit reached; showing partial results.'
        elseif result.code ~= 0 and result.code ~= 1 then note = 'Project scan failed; showing available directories. Check rg and directory access.' end
        choose(note)
      end)
    end)
  end)
  if not ok then choose('Cannot run rg: ' .. tostring(err)) end
end

local function enabled_configs(filetype)
  if vim.lsp.get_configs then return vim.lsp.get_configs { enabled = true, filetype = filetype } end
  -- Compatibility with older 0.12 builds; only inspect already-enabled configs.
  local result = {}
  for name in pairs(vim.lsp._enabled_configs or {}) do
    local config = vim.lsp.config[name]
    if config and config.filetypes and vim.tbl_contains(config.filetypes, filetype) then result[#result + 1] = config end
  end
  return result
end

function M.status_lines(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local ft = vim.bo[bufnr].filetype
  local lines = {
    'Workspace / LSP status', '',
    'Search cwd: ' .. vim.fn.getcwd(),
    'File: ' .. vim.api.nvim_buf_get_name(bufnr),
    'Filetype: ' .. ft,
    'LSP log: ' .. vim.lsp.log.get_filename(), '',
    'Search cwd does not select the LSP root. LSP roots follow each file.', '',
  }
  local clients = vim.lsp.get_clients { bufnr = bufnr }
  if #clients == 0 then lines[#lines + 1] = 'No LSP client is attached.' end
  for _, client in ipairs(clients) do
    local cmd = client.config.cmd
    local executable = type(cmd) == 'table' and cmd[1] or '<Lua transport>'
    vim.list_extend(lines, {
      ('Client: %s (#%d), %s'):format(client.name, client.id, client.initialized and 'initialized' or 'starting'),
      '  Root: ' .. tostring(client.root_dir or client.config.root_dir or '<none>'),
      '  Executable: ' .. executable .. (type(cmd) == 'table' and (' [' .. (vim.fn.exepath(executable) ~= '' and vim.fn.exepath(executable) or 'not on PATH') .. ']') or ''),
    })
    for _, folder in ipairs(client.workspace_folders or {}) do lines[#lines + 1] = '  Workspace folder: ' .. folder.uri end
    if client.name == 'jdtls' then lines[#lines + 1] = '  Initialized does not mean Java import/indexing is complete.' end
    -- Inspect a copy: iterating the live ring consumes progress used by the statusline.
    if client.progress then
      local progress = vim.deepcopy(client.progress)
      local count = 0
      for item in progress do
        local value = item.value
        if type(value) == 'table' then
          local text = table.concat({ value.title or '', value.message or '', value.percentage and (tostring(value.percentage) .. '%') or '' }, ' ')
          if text:find('%S') then lines[#lines + 1] = '  Recent progress: ' .. text end
        end
        count = count + 1
        if count >= 5 then break end
      end
    end
  end
  lines[#lines + 1] = ''
  local configs = enabled_configs(ft)
  local names = {}
  for _, config in ipairs(configs) do names[#names + 1] = config.name or '<unnamed>' end
  lines[#lines + 1] = 'Enabled configurations for this filetype: ' .. (#names > 0 and table.concat(names, ', ') or '<none>')
  if ft == 'java' then
    local ok, java = pcall(require, 'custom.java')
    if ok then
      local success, root = pcall(java.root, bufnr)
      if success then
        lines[#lines + 1] = 'Java project root: ' .. tostring(root or '<none>')
        if root then
          local good, data = pcall(java.data_dir, root)
          if good then lines[#lines + 1] = 'Java cache: ' .. tostring(data) end
        end
      end
    end
    lines[#lines + 1] = 'Java: inspect :JavaLog; use :JavaProject [directory] or :JavaProject auto to change root selection.'
  end
  vim.list_extend(lines, {
    '', 'Checks:',
    '  :checkhealth vim.lsp  - inspect configuration, roots and executables',
    '  :LspLog              - inspect server startup errors',
    '  :LspRestart          - restart clients attached to this file',
    '  :Mason               - inspect installed language servers',
    '  :MasonToolsInstallSync - install configured tools',
  })
  return lines
end

function M.status()
  local lines = M.status_lines()
  vim.cmd 'botright new'
  local buf = vim.api.nvim_get_current_buf()
  vim.bo[buf].buftype = 'nofile'
  vim.bo[buf].bufhidden = 'wipe'
  vim.bo[buf].swapfile = false
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = 'text'
  vim.keymap.set('n', 'q', '<cmd>close<CR>', { buffer = buf, desc = 'Close LSP status' })
end

function M.restart()
  local clients = vim.lsp.get_clients { bufnr = 0 }
  if #clients > 0 then
    for _, client in ipairs(clients) do
      -- Neovim 0.12 Client:_restart preserves all buffers attached to this client.
      -- Do not disable a config: that would stop unrelated roots too.
      if type(client._restart) == 'function' then client:_restart() else
        notify('Restart API unavailable for ' .. client.name .. '; inspect :checkhealth vim.lsp.', vim.log.levels.ERROR)
        return
      end
    end
    notify('Restart requested for clients attached to this file. Use :LspStatus to inspect progress.')
    return
  end
  local configs = enabled_configs(vim.bo.filetype)
  if #configs == 0 then notify('No enabled LSP configuration for this filetype. Use :LspStatus.', vim.log.levels.WARN); return end
  -- Run only Neovim's LSP enable handler, not arbitrary FileType plugin hooks.
  vim.api.nvim_exec_autocmds('FileType', { group = 'nvim.lsp.enable', buffer = 0, modeline = false })
  notify('LSP startup requested. Use :LspStatus and :LspLog if attachment fails.')
end

function M.log()
  vim.cmd('split ' .. vim.fn.fnameescape(vim.lsp.log.get_filename()))
end

function M.setup()
  vim.api.nvim_create_user_command('Workspace', function(opts)
    if opts.args ~= '' then M.set_directory(opts.args) else M.select() end
  end, { nargs = '?', complete = 'dir', desc = 'Choose search cwd; LSP roots follow files', force = true })
  for name, action in pairs { LspStatus = M.status, LspRestart = M.restart, LspLog = M.log } do
    vim.api.nvim_create_user_command(name, action, { force = true })
  end
  for suffix, command in pairs { w = 'Workspace', i = 'LspStatus', x = 'LspRestart', l = 'LspLog' } do
    local key = '<leader>p' .. suffix
    local existing = vim.fn.maparg(key, 'n', false, true)
    local rhs = '<cmd>' .. command .. '<CR>'
    if vim.tbl_isempty(existing) or (existing.rhs or ''):lower() == rhs:lower() then
      vim.keymap.set('n', key, rhs, { desc = command })
    else
      notify('Key already mapped: ' .. key .. '; use :' .. command, vim.log.levels.WARN)
    end
  end
end

return M
