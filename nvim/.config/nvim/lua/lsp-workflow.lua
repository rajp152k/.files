-- Source this file to load the LSP workflow in an existing Neovim session.
vim.pack.add { 'https://github.com/mfussenegger/nvim-jdtls' }
local java = require 'custom.java'
java.setup()
vim.lsp.config('jdtls', java.config())
vim.lsp.enable('jdtls')
require('custom.workspace').setup()
require('custom.java-keymaps').setup()
