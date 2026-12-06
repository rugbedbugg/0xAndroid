vim.cmd.highlight("clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd.syntax("reset")
end
vim.o.background = "dark"
vim.g.colors_name = "0xNix"

local groups = {
  -- Editor UI
  Normal = { fg = "#eceff4", bg = "NONE" },
  NormalFloat = { fg = "#eceff4", bg = "#242424" },
  FloatBorder = { fg = "#ffffff", bg = "#242424" },
  CursorLine = { bg = "#343434" },
  CursorLineNr = { fg = "#ffffff", bold = true },
  LineNr = { fg = "#6b6b6b" },
  -- The line between the numbers and the text matches window splits.
  LineNrSeparator = { link = "WinSeparator" },
  SignColumn = { bg = "NONE" },
  WinSeparator = { fg = "#444444", bg = "NONE" },
  MatchParen = { fg = "#ffffff", bold = true, underline = true },
  NonText = { fg = "#6b6b6b", bg = "NONE" },
  EndOfBuffer = { fg = "#444444" },
  Whitespace = { fg = "#444444" },
  SpecialKey = { fg = "#444444" },
  ColorColumn = { bg = "#2a2a2a" },
  Folded = { fg = "#6b6b6b", bg = "#2a2a2a" },
  Conceal = { fg = "#6b6b6b", bg = "NONE" },

  -- Selection and search
  Visual = { fg = "#242424", bg = "#eceff4" },
  Search = { fg = "#242424", bg = "#e5c07b" },
  IncSearch = { fg = "#242424", bg = "#ffffff" },
  CurSearch = { fg = "#242424", bg = "#ffffff" },

  -- Completion menu
  Pmenu = { fg = "#eceff4", bg = "#343434" },
  PmenuSel = { fg = "#242424", bg = "#eceff4", bold = true },
  PmenuSbar = { bg = "#3c3c3c" },
  PmenuThumb = { bg = "#6b6b6b" },

  -- Statusline, tabline and messages
  StatusLine = { fg = "#eceff4", bg = "NONE" },
  StatusLineNC = { fg = "#6b6b6b", bg = "NONE" },
  StatusLineDim = { fg = "#6b6b6b", bg = "NONE" },
  -- The mode block. Normal mode is reverse video, like fuzzel's
  -- selection. The other modes take waybar's stat hues.
  StatusModeNormal = { fg = "#242424", bg = "#ffffff", bold = true },
  StatusModeInsert = { fg = "#242424", bg = "#98c379", bold = true },
  StatusModeVisual = { fg = "#242424", bg = "#c678dd", bold = true },
  StatusModeReplace = { fg = "#242424", bg = "#9e63af", bold = true },
  StatusModeCommand = { fg = "#242424", bg = "#e5c07b", bold = true },
  StatusModeTerminal = { fg = "#242424", bg = "#56b6c2", bold = true },
  TabLine = { fg = "#6b6b6b", bg = "NONE" },
  TabLineFill = { bg = "NONE" },
  TabLineSel = { fg = "#ffffff", bg = "NONE", bold = true },
  ErrorMsg = { fg = "#e06c75" },
  WarningMsg = { fg = "#e5c07b" },
  MoreMsg = { fg = "#98c379" },
  Question = { fg = "#98c379" },

  -- Spell
  SpellBad = { sp = "#e06c75", undercurl = true },
  SpellCap = { sp = "#e5c07b", undercurl = true },
  SpellRare = { sp = "#c678dd", undercurl = true },
  SpellLocal = { sp = "#9e63af", undercurl = true },

  -- Diff
  DiffAdd = { bg = "#414c39" },
  DiffChange = { bg = "#4b4335" },
  DiffDelete = { bg = "#533638" },
  DiffText = { bg = "#5e533e" },
  Added = { fg = "#98c379" },
  Changed = { fg = "#e5c07b" },
  Removed = { fg = "#e06c75" },

  -- Diagnostics
  DiagnosticError = { fg = "#e06c75" },
  DiagnosticWarn = { fg = "#e5c07b" },
  DiagnosticInfo = { fg = "#56b6c2" },
  DiagnosticHint = { fg = "#9e63af" },
  DiagnosticOk = { fg = "#98c379" },
  DiagnosticUnderlineError = { sp = "#e06c75", undercurl = true },
  DiagnosticUnderlineWarn = { sp = "#e5c07b", undercurl = true },
  DiagnosticUnderlineInfo = { sp = "#56b6c2", undercurl = true },
  DiagnosticUnderlineHint = { sp = "#9e63af", undercurl = true },
  DiagnosticUnderlineOk = { sp = "#98c379", undercurl = true },
  DiagnosticDeprecated = { sp = "#6b6b6b", strikethrough = true },
  ["@lsp.mod.deprecated"] = { sp = "#6b6b6b", strikethrough = true },

  -- Groups Neovim colours by default
  CursorColumn = { bg = "#343434" },
  QuickFixLine = { fg = "#56b6c2" },
  ModeMsg = { fg = "#98c379" },
  OkMsg = { fg = "#98c379" },
  WinBar = { fg = "#eceff4", bg = "NONE" },
  WinBarNC = { fg = "#6b6b6b", bg = "NONE" },
  FloatShadow = { bg = "#3c3c3c", blend = 80 },
  FloatShadowThrough = { bg = "#3c3c3c", blend = 100 },
  PmenuShadow = { bg = "#3c3c3c", blend = 80 },
  PmenuShadowThrough = { bg = "#3c3c3c", blend = 100 },
  RedrawDebugClear = { bg = "#4b4335" },
  RedrawDebugComposed = { bg = "#414c39" },
  RedrawDebugRecompose = { bg = "#533638" },

  -- Syntax
  Comment = { fg = "#6b6b6b" },
  String = { fg = "#98c379" },
  Number = { fg = "#e5c07b" },
  Boolean = { fg = "#e5c07b" },
  Constant = { fg = "#e5c07b" },
  Function = { fg = "#56b6c2" },
  Statement = { fg = "#c678dd" },
  Operator = { fg = "#9e63af" },
  Type = { fg = "#e5c07b" },
  PreProc = { fg = "#e06c75" },
  Special = { fg = "#9e63af" },
  Delimiter = { fg = "#6b6b6b" },
  Error = { fg = "#e06c75", bg = "NONE" },
  Todo = { fg = "#242424", bg = "#e5c07b", bold = true },
  Title = { fg = "#ffffff", bold = true },
  Identifier = { fg = "#eceff4" },
  Directory = { fg = "#56b6c2" },

  -- Tree-sitter captures that differ from their fallback groups
  ["@variable"] = { fg = "#eceff4" },
  ["@variable.builtin"] = { fg = "#9e63af" },
  ["@property"] = { fg = "#eceff4" },
  ["@constructor"] = { fg = "#e5c07b" },
  ["@punctuation.bracket"] = { fg = "#6b6b6b" },
  ["@markup.heading"] = { fg = "#ffffff", bold = true },
  ["@markup.link"] = { fg = "#56b6c2", underline = true },
  ["@markup.italic"] = { italic = false },

  -- netrw, in GNU ls's default colours as foot draws them. The thin
  -- listing takes each name's colour from ls itself. These cover the
  -- other styles. Executables would otherwise link to PreProc, which
  -- is the alert red.
  netrwDir = { fg = "#61afef", bold = true },
  netrwPlain = { fg = "#eceff4" },
  netrwSymLink = { fg = "#56b6c2", bold = true },
  netrwLink = { fg = "#56b6c2", bold = true },
  netrwExe = { fg = "#98c379", bold = true },
  netrwClassify = { fg = "#6b6b6b" },
  netrwTreeBar = { fg = "#444444" },
  netrwMarkFile = { fg = "#242424", bg = "#e5c07b" },
  netrwGray = { fg = "#6b6b6b" },
  -- The banner box. Its border takes the swap purple. It is the one
  -- hue outside the terminal's 16, so no name in the listing shares it.
  -- The view's settings take waybar's stat hues. The column names sit
  -- on its last line.
  NetrwBorder = { fg = "#9e63af" },
  NetrwInfo = { fg = "#6b6b6b" },
  NetrwLabel = { fg = "#8a8a8a" },
  NetrwSort = { fg = "#56b6c2", bold = true },
  NetrwDotfiles = { fg = "#e5c07b", bold = true },
  NetrwView = { fg = "#98c379", bold = true },
  NetrwHeader = { fg = "#6b6b6b", underline = true },
}

for group, spec in pairs(groups) do
  vim.api.nvim_set_hl(0, group, spec)
end

-- The colours of :terminal, the same 16 as foot's.
vim.g.terminal_color_0 = "#2a2a2a"
vim.g.terminal_color_1 = "#e06c75"
vim.g.terminal_color_2 = "#98c379"
vim.g.terminal_color_3 = "#e5c07b"
vim.g.terminal_color_4 = "#61afef"
vim.g.terminal_color_5 = "#c678dd"
vim.g.terminal_color_6 = "#56b6c2"
vim.g.terminal_color_7 = "#eceff4"
vim.g.terminal_color_8 = "#6b6b6b"
vim.g.terminal_color_9 = "#e06c75"
vim.g.terminal_color_10 = "#98c379"
vim.g.terminal_color_11 = "#e5c07b"
vim.g.terminal_color_12 = "#61afef"
vim.g.terminal_color_13 = "#c678dd"
vim.g.terminal_color_14 = "#56b6c2"
vim.g.terminal_color_15 = "#eceff4"
