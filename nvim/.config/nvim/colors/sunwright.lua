-- Sunwright: cream paper, dark ink, and warm accents from Ghostty's light palette.

local palette = {
  bg = '#f9f5d7',
  bg_dark = '#eee5be',
  bg_float = '#f3ebc8',
  bg_highlight = '#f0e5ba',
  bg_selection = '#e6d6a2',
  bg_yellow = '#f1e1ac',
  bg_orange = '#f3dfbf',
  bg_green = '#e8e8bf',
  bg_blue = '#dfe8e2',
  bg_purple = '#eee0d9',
  bg_red = '#f2dac6',
  fg = '#1d2021',
  fg_bright = '#1d2021',
  fg_dim = '#504945',
  green = '#4e550d',
  green_dark = '#65643a',
  blue = '#173f5f',
  blue_dim = '#205078',
  purple = '#702653',
  cyan = '#71382a',
  yellow = '#755000',
  orange = '#874200',
  red = '#9d0006',
  gray = '#665c54',
  contrast = '#f9f5d7',
  white = '#ffffff',
}

local function hl(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

local function statusline_hl(group, bg, bold)
  hl(group, { fg = palette.green, bg = bg, sp = palette.green, bold = bold, overline = true, underdotted = true })
end
local function apply()
  vim.o.background = 'light'
  vim.cmd.highlight('clear')
  vim.g.colors_name = 'sunwright'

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

  -- Agentic ACP panels.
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

  -- Match the ANSI palette used by Ghostty's cream theme.
  local ansi = {
    '#1d2021', '#9d0006', '#874200', '#755000', '#173f5f', '#702653', '#71382a', '#f9f5d7',
    '#504945', '#b3190b', '#a34400', '#8f3f00', '#205078', '#8f3f71', '#914834', '#ffffff',
  }
  for index, color in ipairs(ansi) do
    vim.g['terminal_color_' .. (index - 1)] = color
  end
end

apply()
