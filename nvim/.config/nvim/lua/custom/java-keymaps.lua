local M = {}

function M.setup()
  local prefix = '<leader>pj'
  -- A running Neovim may still have the old one-step Java project mapping.
  local old = vim.fn.maparg(prefix, 'n', false, true)
  if old.buffer == 0 and (old.rhs or ''):lower() == '<cmd>javaproject<cr>' then
    vim.keymap.del('n', prefix)
  end

  local ok, which_key = pcall(require, 'which-key')
  if ok then which_key.add { { prefix, group = 'Java' } } end

  for _, entry in ipairs {
    { 'j', 'JavaProject', 'Choose Java import root' },
    { 'a', 'JavaProject auto', 'Restore default Java root' },
    { 'w', 'Workspace', 'Choose search directory' },
    { 'i', 'LspStatus', 'Show LSP status' },
    { 'x', 'LspRestart', 'Restart attached LSP clients' },
    { 'l', 'JavaLog', 'Open Java server log' },
    { 'L', 'LspLog', 'Open Neovim LSP log' },
  } do
    vim.keymap.set('n', prefix .. entry[1], '<cmd>' .. entry[2] .. '<CR>', { desc = entry[3] })
  end

  for key, all in pairs { u = false, U = true } do
    vim.keymap.set('n', prefix .. key, function()
      if vim.fn.exists(':JdtUpdateConfig') ~= 2 then
        vim.notify('Open a Java file and wait for JDTLS to attach.', vim.log.levels.WARN)
        return
      end
      vim.cmd.JdtUpdateConfig { bang = all }
    end, { desc = all and 'Update all imported Java projects' or 'Update Java project build configuration' })
  end
end

return M