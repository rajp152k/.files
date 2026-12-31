-- Load plugin modules in order.

require 'kickstart.plugins.gitsigns'
require 'kickstart.plugins.which-key'
require 'kickstart.plugins.colorscheme'
require 'kickstart.plugins.mini'
require 'kickstart.plugins.telescope'
require 'kickstart.plugins.lspconfig'
require 'kickstart.plugins.treesitter'

-- Local Markdown, Autolith, and Neogit configuration.
require 'custom.plugins'

vim.cmd.colorscheme('sunwright')

-- vim: ts=2 sts=2 sw=2 et
