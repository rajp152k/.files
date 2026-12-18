local function gh(repo) return 'https://github.com/' .. repo end

-- [[ LSP Configuration ]]
-- Brief aside: **What is LSP?**
--
-- LSP is an initialism you've probably heard, but might not understand what it is.
--
-- LSP stands for Language Server Protocol. It's a protocol that helps editors
-- and language tooling communicate in a standardized fashion.
--
-- In general, you have a "server" which is some tool built to understand a particular
-- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
-- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
-- processes that communicate with some "client" - in this case, Neovim!
--
-- LSP provides Neovim with features like:
--  - Go to definition
--  - Find references
--  - Autocompletion
--  - Symbol Search
--  - and more!
--
-- Thus, Language Servers are external tools that must be installed separately from
-- Neovim. This is where `mason` and related plugins come into play.
--
-- If you're wondering about lsp vs treesitter, you can check out the wonderfully
-- and elegantly composed help section, `:help lsp-vs-treesitter`

-- Use the thinnest available terminal frame for LSP information floats.
-- Neovim 0.12's vim.lsp.buf.hover reads this global option directly.
local popup_border = 'single'
vim.o.winborder = popup_border
vim.diagnostic.config { float = { border = popup_border } }

--  This function gets run when an LSP attaches to a particular buffer.
--    That is to say, every time a new file is opened that is associated with
--    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
--    function will be executed to configure the current buffer
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
  callback = function(event)
    -- NOTE: Remember that Lua is a real programming language, and as such it is possible
    -- to define small helper and utility functions so you don't have to repeat yourself.
    --
    -- In this case, we create a function that lets us more easily define mappings specific
    -- for LSP related items. It sets the mode, buffer and description for us each time.
    local map = function(keys, func, desc, mode)
      mode = mode or 'n'
      vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
    end


      -- Show hover documentation for the symbol under the cursor.
      map('K', vim.lsp.buf.hover, 'Hover Documentation')

    -- Rename the variable under your cursor.
    --  Most Language Servers support renaming across files, etc.
    map('grn', vim.lsp.buf.rename, '[R]e[n]ame')

    -- Execute a code action, usually your cursor needs to be on top of an error
    -- or a suggestion from your LSP for this to activate.
    map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })

    -- WARN: This is not Goto Definition, this is Goto Declaration.
    --  For example, in C this would take you to the header.
    map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

    -- The following two autocommands are used to highlight references of the
    -- word under your cursor when your cursor rests there for a little while.
    --    See `:help CursorHold` for information about when this is executed
    --
    -- When you move your cursor, the highlights will be cleared (the second autocommand).
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method('textDocument/documentHighlight', event.buf) then
      local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.document_highlight,
      })

      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.clear_references,
      })

      vim.api.nvim_create_autocmd('LspDetach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
        callback = function(event2)
          vim.lsp.buf.clear_references()
          vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
        end,
      })
    end

    -- The following code creates a keymap to toggle inlay hints in your
    -- code, if the language server you are using supports them
    --
    -- This may be unwanted, since they displace some of your code
    if client and client:supports_method('textDocument/inlayHint', event.buf) then
      map('<leader>th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end, '[T]oggle Inlay [H]ints')
    end
  end,
})

-- Launchers may omit Homebrew's bin directory. Prefer the current shell's SDK.
local dart = vim.fn.exepath('dart')
if dart == '' then
  for _, candidate in ipairs { '/opt/homebrew/bin/dart', '/usr/local/bin/dart' } do
    if vim.fn.executable(candidate) == 1 then
      dart = candidate
      break
    end
  end
end

-- Keep all supported languages available for code exploration.
-- The matching Mason packages are listed below; Dart ships with Flutter.
--  See `:help lsp-config` for information about keys and how to configure
---@type table<string, vim.lsp.Config>
local servers = {
  clangd = {},
  gopls = {},
  jdtls = require('custom.java').config(),
  dartls = dart == '' and {} or { cmd = { dart, 'language-server', '--protocol=lsp' } },
  kotlin_lsp = {
    -- Import the whole Gradle build instead of a nested Android app module.
    root_markers = { { 'settings.gradle', 'settings.gradle.kts' }, { 'pom.xml', 'build.gradle', 'build.gradle.kts', 'workspace.json' } },
  },
  pyright = {},
  ruff = {
    on_attach = function(client)
      -- Prefer pyright for Python language features; keep ruff focused on diagnostics and code actions.
      client.server_capabilities.hoverProvider = false
      client.server_capabilities.documentFormattingProvider = false
      client.server_capabilities.documentRangeFormattingProvider = false
    end,
  },
  rust_analyzer = {},
  -- Installed outside Mason with Homebrew. Keep Clojure LSP in the explicit enable list.
  clojure_lsp = {},
  --
  -- Some languages (like typescript) have entire language plugins that can be useful:
  --    https://github.com/pmizio/typescript-tools.nvim
  --
  -- But for many setups, the LSP (`ts_ls`) will work just fine
  ts_ls = {
    on_attach = function(client)
      -- Code is read-only here; do not offer a formatter in place of navigation.
      client.server_capabilities.documentFormattingProvider = false
      client.server_capabilities.documentRangeFormattingProvider = false
    end,
    settings = {
      javascript = { format = { enable = false } },
      typescript = { format = { enable = false } },
    },
  },

  eslint = {
    on_attach = function(client)
      -- Keep ESLint for diagnostics and actions, not formatting.
      client.server_capabilities.documentFormattingProvider = false
      client.server_capabilities.documentRangeFormattingProvider = false
    end,
    settings = {
      workingDirectories = { mode = 'auto' },
    },
  },

  marksman = {},

  -- Special Lua Config, as recommended by neovim help docs
  lua_ls = {
    on_init = function(client)
      if client.workspace_folders then
        local path = client.workspace_folders[1].name
        if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
      end

      client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
        runtime = {
          version = 'LuaJIT',
          path = { 'lua/?.lua', 'lua/?/init.lua' },
        },
        workspace = {
          checkThirdParty = false,
          -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
          --  See https://github.com/neovim/nvim-lspconfig/issues/3189
          library = vim.tbl_extend('force', vim.api.nvim_get_runtime_file('', true), {
            '${3rd}/luv/library',
            '${3rd}/busted/library',
          }),
        },
      })
    end,
  },
}

vim.pack.add {
  gh 'neovim/nvim-lspconfig',
  -- Java source/JAR buffers and build commands; native vim.lsp.enable owns the client.
  gh 'mfussenegger/nvim-jdtls',
  gh 'mason-org/mason.nvim',
  gh 'WhoIsSethDaniel/mason-tool-installer.nvim',
}

-- Mason manages portable servers; the Flutter SDK supplies dartls.
require('mason').setup {}

-- Use Mason package identifiers, which differ from some Neovim config names
-- (e.g. lua_ls -> lua-language-server, ts_ls -> typescript-language-server).
local ensure_installed = {
  'clangd',
  'gopls',
  'jdtls',
  'kotlin-lsp',
  'pyright',
  'ruff',
  'eslint-lsp',
  'marksman',
  'lua-language-server',
  'typescript-language-server',
  'rust-analyzer',
}

require('mason-tool-installer').setup { ensure_installed = ensure_installed }

require('custom.java').setup()
require('custom.workspace').setup()
require('custom.java-keymaps').setup()

for name, server in pairs(servers) do
  vim.lsp.config(name, server)
  vim.lsp.enable(name)
end

-- vim: ts=2 sts=2 sw=2 et
