-- Bit-Mage: green text on black, with violet selection and distinct semantic colors.

local palette = {
  bg = '#000000',
  bg_dark = '#000000',
  bg_float = '#000000',
  bg_highlight = '#002b00',
  bg_selection = '#2a0040',
  bg_yellow = '#3b2e00',
  bg_orange = '#4d2d00',
  bg_green = '#003b00',
  bg_blue = '#17152b',
  bg_purple = '#2a0040',
  bg_red = '#3b1010',
  fg = '#00ff00',
  fg_bright = '#ffffff',
  fg_dim = '#39ff14',
  green = '#00ff00',
  green_dark = '#006600',
  blue = '#7b68ee',
  blue_dim = '#4b4268',
  purple = '#bc8cff',
  cyan = '#00ffff',
  yellow = '#ffd700',
  orange = '#ffaf00',
  red = '#ff5f5f',
  gray = '#808080',
  contrast = '#000000',
  white = '#ffffff',
}

local function hl(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

local function statusline_hl(group, bg, bold)
  hl(group, { fg = palette.green, bg = bg, sp = palette.green, bold = bold, overline = true, underdotted = true })
end
local function apply()
  vim.g.colors_name = 'bit-mage'

  hl('Normal', { fg = palette.fg, bg = palette.bg })
  hl('NormalNC', { fg = palette.fg_dim, bg = palette.bg })
  hl('NormalFloat', { fg = palette.fg, bg = palette.bg_float })
  hl('FloatBorder', { fg = palette.green, bg = palette.bg_float })
  hl('SignColumn', { fg = palette.fg_dim, bg = palette.bg })
  hl('LineNr', { fg = palette.green_dark, bg = palette.bg })
  hl('CursorLineNr', { fg = palette.fg_bright, bg = palette.bg_highlight, bold = true })
  hl('CursorLine', { bg = palette.bg_highlight })
  hl('ColorColumn', { bg = palette.bg_float })
  hl('Visual', { bg = palette.bg_selection })
  -- Bright text is reserved for active targets; surfaces remain black or deep green.
  hl('Search', { fg = palette.contrast, bg = palette.yellow, bold = true })
  hl('IncSearch', { fg = palette.contrast, bg = palette.orange, bold = true })
  hl('CurSearch', { fg = palette.contrast, bg = palette.orange, bold = true })
  hl('MatchParen', { fg = palette.contrast, bg = palette.purple, bold = true })
  hl('Pmenu', { fg = palette.fg, bg = palette.bg_float })
  hl('PmenuSel', { fg = palette.contrast, bg = palette.green, bold = true })
  hl('PmenuThumb', { bg = palette.green_dark })
  -- A global statusline makes horizontal split separators visible as their own row.
  vim.o.laststatus = 3
  vim.opt.fillchars:append { vert = '┃', horiz = '━', horizup = '┻', horizdown = '┳',
    vertleft = '┫', vertright = '┣', verthoriz = '╋' }
  hl('WinSeparator', { fg = palette.green, bg = palette.bg })
  hl('VertSplit', { link = 'WinSeparator' })
  statusline_hl('StatusLine', palette.bg_float)
  statusline_hl('StatusLineNC', palette.bg_dark)
  statusline_hl('StatusLineTerm', palette.bg_float)
  statusline_hl('StatusLineTermNC', palette.bg_dark)
  hl('WinBar', { fg = palette.fg_bright, bg = palette.bg, bold = true })
  hl('WinBarNC', { fg = palette.fg_dim, bg = palette.bg })
  hl('FoldColumn', { fg = palette.green_dark, bg = palette.bg })
  hl('CursorLineFold', { fg = palette.fg_bright, bg = palette.bg_highlight })
  hl('CursorLineSign', { fg = palette.fg_bright, bg = palette.bg_highlight })
  hl('Folded', { fg = palette.cyan, bg = palette.bg_float })
  hl('NonText', { fg = palette.green_dark, bg = palette.bg })
  hl('EndOfBuffer', { fg = palette.bg_dark, bg = palette.bg })
  hl('MsgSeparator', { fg = palette.blue_dim, bg = palette.bg })
  hl('MsgArea', { fg = palette.fg, bg = palette.bg })
  hl('ModeMsg', { fg = palette.fg_bright, bg = palette.bg, bold = true })
  hl('MoreMsg', { fg = palette.green, bg = palette.bg })
  hl('Question', { fg = palette.cyan, bg = palette.bg })
  hl('WildMenu', { fg = palette.contrast, bg = palette.green, bold = true })
  statusline_hl('MiniStatuslineModeNormal', palette.bg_blue, true)
  statusline_hl('MiniStatuslineModeInsert', palette.bg_green, true)
  statusline_hl('MiniStatuslineModeVisual', palette.bg_purple, true)
  statusline_hl('MiniStatuslineModeReplace', palette.bg_red, true)
  statusline_hl('MiniStatuslineModeCommand', palette.bg_yellow, true)
  statusline_hl('MiniStatuslineModeOther', palette.bg_orange, true)
  statusline_hl('MiniStatuslineDevinfo', palette.bg_highlight)
  statusline_hl('MiniStatuslineFilename', palette.bg_float, true)
  statusline_hl('MiniStatuslineFileinfo', palette.bg_highlight)
  statusline_hl('MiniStatuslineInactive', palette.bg_dark)
  hl('TabLine', { fg = palette.fg_dim, bg = palette.bg_float })
  hl('TabLineSel', { fg = palette.fg_bright, bg = palette.bg_dark, bold = true })

  hl('Comment', { fg = palette.gray })
  hl('Constant', { fg = palette.green })
  hl('String', { fg = palette.green })
  hl('Character', { fg = palette.green })
  hl('Number', { fg = palette.yellow })
  hl('Boolean', { fg = palette.yellow })
  hl('Identifier', { fg = palette.fg })
  hl('Function', { fg = palette.fg_bright, bold = true })
  hl('Statement', { fg = palette.blue })
  hl('Conditional', { fg = palette.blue, bold = true })
  hl('Repeat', { fg = palette.blue, bold = true })
  hl('Operator', { fg = palette.cyan })
  hl('Keyword', { fg = palette.blue, bold = true })
  hl('PreProc', { fg = palette.purple })
  hl('Type', { fg = palette.blue })
  hl('Special', { fg = palette.cyan })
  hl('Underlined', { fg = palette.cyan, underline = true })
  hl('Todo', { fg = palette.contrast, bg = palette.orange, bold = true })

  hl('@variable', { fg = palette.fg })
  hl('@variable.builtin', { fg = palette.cyan })
  hl('@constant', { fg = palette.green })
  hl('@constant.builtin', { fg = palette.yellow })
  hl('@string', { fg = palette.green })
  hl('@number', { fg = palette.yellow })
  hl('@function', { fg = palette.fg_bright, bold = true })
  hl('@function.builtin', { fg = palette.cyan })
  hl('@keyword', { fg = palette.blue, bold = true })
  hl('@keyword.return', { fg = palette.purple, bold = true })
  hl('@type', { fg = palette.blue })
  hl('@property', { fg = palette.green })
  hl('@punctuation', { fg = palette.fg_dim })
  hl('@tag', { fg = palette.blue })
  hl('@tag.attribute', { fg = palette.green })
  hl('@markup.heading', { fg = palette.fg_bright, bold = true })
  hl('@markup.link', { fg = palette.cyan, underline = true })
  hl('@markup.raw', { fg = palette.green })

  hl('DiagnosticError', { fg = palette.red })
  hl('DiagnosticWarn', { fg = palette.orange })
  hl('DiagnosticInfo', { fg = palette.cyan })
  hl('DiagnosticHint', { fg = palette.green })
  hl('DiagnosticUnderlineError', { undercurl = true, sp = palette.red })
  hl('DiagnosticUnderlineWarn', { undercurl = true, sp = palette.orange })
  hl('DiagnosticUnderlineInfo', { undercurl = true, sp = palette.cyan })
  hl('DiagnosticUnderlineHint', { undercurl = true, sp = palette.green })

  hl('DiffAdd', { fg = palette.green, bg = palette.bg_green })
  hl('DiffChange', { fg = palette.yellow, bg = palette.bg_yellow })
  hl('DiffDelete', { fg = palette.red, bg = palette.bg_red })
  hl('DiffText', { fg = palette.fg_bright, bg = palette.bg_orange, bold = true })
  hl('Added', { fg = palette.green })
  hl('Changed', { fg = palette.orange })
  hl('Removed', { fg = palette.red })
  hl('GitSignsAdd', { fg = palette.green })
  hl('GitSignsChange', { fg = palette.orange })
  hl('GitSignsDelete', { fg = palette.red })
  hl('GitSignsStagedAddLn', { fg = palette.fg, bg = palette.bg_green })
  hl('GitSignsStagedUntrackedLn', { fg = palette.fg, bg = palette.bg_green })
  hl('GitSignsStagedChangeLn', { fg = palette.fg, bg = palette.bg_yellow })
  hl('GitSignsStagedChangedeleteLn', { fg = palette.fg, bg = palette.bg_orange })

  hl('TelescopeBorder', { fg = palette.blue, bg = palette.bg_float })
  hl('TelescopeNormal', { fg = palette.fg, bg = palette.bg_float })
  hl('TelescopeSelection', { fg = palette.fg_bright, bg = palette.bg_highlight, bold = true })
  hl('TelescopeMatching', { fg = palette.yellow, bold = true })
  hl('WhichKey', { fg = palette.fg_bright, bold = true })
  hl('WhichKeyDesc', { fg = palette.green })
  hl('WhichKeyGroup', { fg = palette.blue })
  hl('MarkdownH1', { fg = palette.blue, bold = true })
  hl('MarkdownH2', { fg = palette.green, bold = true })
  hl('MarkdownCode', { fg = palette.green, bg = palette.bg_float })

  -- render-markdown uses full-width heading backgrounds.
  local heading_backgrounds = {
    palette.bg_blue,
    palette.bg_green,
    palette.bg_yellow,
    palette.bg_purple,
    palette.bg_orange,
    palette.bg_red,
  }
  local heading_foregrounds = {
    palette.blue,
    palette.green,
    palette.yellow,
    palette.purple,
    palette.orange,
    palette.red,
  }
  for level = 1, 6 do
    hl('RenderMarkdownH' .. level, { fg = heading_foregrounds[level], bold = true })
    hl('RenderMarkdownH' .. level .. 'Bg', {
      fg = palette.fg_bright,
      bg = heading_backgrounds[level],
      bold = true,
    })
  end

  -- Keep Neogit's filled rows consistent with the rest of the editor.
  hl('NeogitActiveItem', { fg = palette.fg_bright, bg = palette.bg_selection, bold = true })
  hl('NeogitDiffDelete', { fg = palette.red, bg = palette.bg_red })
  hl('NeogitDiffDeleteHighlight', { fg = palette.fg_bright, bg = palette.bg_red })
  hl('NeogitDiffHeaderHighlight', { fg = palette.fg_bright, bg = palette.bg_selection, bold = true })
  hl('NeogitHunkHeader', { fg = palette.fg_bright, bg = palette.bg_selection, bold = true })
  hl('NeogitHunkMergeHeader', { fg = palette.fg_bright, bg = palette.bg_purple, bold = true })

  -- Agentic ACP panels: use the Bit-Mage green and violet palette, not the default blue title bar.
  hl('AgenticTitle', { fg = palette.fg_bright, bg = palette.bg_green, bold = true })
  hl('AgenticCodeBlockFence', { fg = palette.green })
  hl('AgenticStatusPending', { fg = palette.purple, bg = palette.bg_purple })
  hl('AgenticStatusCompleted', { fg = palette.green, bg = palette.bg_green })
  hl('AgenticStatusFailed', { fg = palette.red, bg = palette.bg_red })
  hl('AgenticPermissionButtonAllow', { fg = palette.fg_bright, bg = palette.bg_green, bold = true })
  hl('AgenticPermissionButtonReject', { fg = palette.fg_bright, bg = palette.bg_red, bold = true })
  hl('AgenticPermissionButtonInactive', { fg = palette.fg_dim, bg = palette.bg_float })
  hl('AgenticDiffAddWord', { fg = palette.fg_bright, bg = palette.bg_green, bold = true })
  hl('AgenticDiffDeleteWord', { fg = palette.fg_bright, bg = palette.bg_red, bold = true })
  hl('AgenticThinking', { fg = palette.fg_dim, italic = true })

  -- Keep terminal applications in Neovim aligned with Ghostty's Bit-Mage palette.
  vim.g.terminal_color_0 = '#000000'
  vim.g.terminal_color_1 = '#ff5f5f'
  vim.g.terminal_color_2 = '#00ff7f'
  vim.g.terminal_color_3 = '#ffaf00'
  vim.g.terminal_color_4 = '#7b68ee'
  vim.g.terminal_color_5 = '#bc8cff'
  vim.g.terminal_color_6 = '#00ffff'
  vim.g.terminal_color_7 = '#22dd22'
  vim.g.terminal_color_8 = '#808080'
  vim.g.terminal_color_9 = '#ff5f5f'
  vim.g.terminal_color_10 = '#00ff00'
  vim.g.terminal_color_11 = '#ffd700'
  vim.g.terminal_color_12 = '#7b68ee'
  vim.g.terminal_color_13 = '#d2a8ff'
  vim.g.terminal_color_14 = '#00ffff'
  vim.g.terminal_color_15 = '#ffffff'
end

vim.api.nvim_create_autocmd({ 'ColorScheme', 'VimEnter' }, {
    group = vim.api.nvim_create_augroup('bit_mage_theme', { clear = true }),
  callback = apply,
})

apply()
