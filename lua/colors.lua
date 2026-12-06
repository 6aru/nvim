-- Near-black monochrome with soft grey highlights.
local M = {}

-- true: use the terminal's own background. false: solid pure black.
local TRANSPARENT = true
local BG = TRANSPARENT and "NONE" or "#000000"

local c = {
  bg = BG, bg2 = BG, surf = BG, ink = "#000000", line = "#131313",
  sel = "#1a1a1a", vis = "#262626", border = "#2a2a2a", sep = "#181818",
  ln = "#2c2c2c", faint = "#4a4a4a", dim = "#6a6a6a", mid = "#8a8a8a",
  soft = "#a0a0a0", light = "#b8b8b8", fg = "#cfcfcf", bright = "#d8d8d8",
  white = "#f0f0f0",
}

local groups = {
  -- editor
  Normal = { fg = c.fg, bg = c.bg },
  NormalNC = { fg = c.fg, bg = c.bg },
  NormalFloat = { fg = c.fg, bg = c.bg2 },
  FloatBorder = { fg = c.border, bg = c.bg2 },
  FloatTitle = { fg = c.light, bg = c.bg2 },
  CursorLine = { bg = c.line },
  CursorLineNr = { fg = c.light, bg = c.line },
  LineNr = { fg = c.ln },
  SignColumn = { bg = c.bg },
  EndOfBuffer = { fg = c.ln },
  NonText = { fg = c.ln },
  Whitespace = { fg = c.ln },
  SpecialKey = { fg = c.ln },
  Visual = { bg = c.vis },
  Search = { fg = c.white, bg = "#303030" },
  IncSearch = { fg = c.ink, bg = c.light },
  CurSearch = { fg = c.ink, bg = c.light },
  MatchParen = { fg = c.white, bold = true, underline = true },
  Pmenu = { fg = c.dim, bg = "#101010" },
  PmenuSel = { fg = c.bright, bg = c.sel },
  StatusLine = { fg = c.dim, bg = c.surf },
  StatusLineNC = { fg = c.faint, bg = c.surf },
  WinSeparator = { fg = c.sep, bg = c.bg },
  VertSplit = { fg = c.sep, bg = c.bg },
  MsgArea = { fg = c.dim },
  ErrorMsg = { fg = c.white, bold = true },
  WarningMsg = { fg = c.light },
  ModeMsg = { fg = c.dim },
  MoreMsg = { fg = c.mid },
  Question = { fg = c.mid },
  Title = { fg = c.white, bold = true },
  Directory = { fg = c.mid },
  Folded = { fg = c.faint, bg = c.line },
  ColorColumn = { bg = c.line },
  Conceal = { fg = c.dim },
  SpellBad = { undercurl = true, sp = c.dim },
  QuickFixLine = { bg = c.sel },

  -- syntax (also covers treesitter groups through their default links)
  Comment = { fg = c.faint, italic = true },
  Constant = { fg = c.light },
  String = { fg = c.soft },
  Character = { fg = c.soft },
  Number = { fg = c.light },
  Boolean = { fg = c.light },
  Float = { fg = c.light },
  Identifier = { fg = c.fg },
  Function = { fg = c.bright },
  Statement = { fg = c.mid },
  Conditional = { link = "Statement" },
  Repeat = { link = "Statement" },
  Label = { link = "Statement" },
  Operator = { fg = c.dim },
  Keyword = { link = "Statement" },
  Exception = { link = "Statement" },
  PreProc = { fg = c.mid },
  Include = { link = "PreProc" },
  Define = { link = "PreProc" },
  Macro = { link = "PreProc" },
  PreCondit = { link = "PreProc" },
  Type = { fg = c.mid },
  StorageClass = { link = "Type" },
  Structure = { link = "Type" },
  Typedef = { link = "Type" },
  Special = { fg = c.soft },
  SpecialChar = { link = "Special" },
  Tag = { link = "Special" },
  Delimiter = { fg = c.dim },
  SpecialComment = { link = "Special" },
  Debug = { link = "Special" },
  Underlined = { underline = true },
  Error = { fg = c.white, bg = "#3a3a3a" },
  Todo = { fg = c.white, bold = true },

  -- markdown (regex syntax and treesitter)
  markdownH1 = { fg = c.white, bold = true },
  markdownH2 = { fg = c.white, bold = true },
  markdownH3 = { fg = c.white, bold = true },
  markdownH4 = { fg = c.bright, bold = true },
  markdownH5 = { fg = c.bright, bold = true },
  markdownH6 = { fg = c.bright, bold = true },
  markdownHeadingDelimiter = { fg = c.faint },
  markdownBold = { fg = "#e0e0e0", bold = true },
  markdownItalic = { fg = c.bright, italic = true },
  markdownBoldItalic = { fg = "#e0e0e0", bold = true, italic = true },
  markdownCode = { fg = c.mid, bg = "#141414" },
  markdownCodeBlock = { fg = c.mid },
  markdownCodeDelimiter = { fg = c.faint },
  markdownLinkText = { fg = c.soft, underline = true },
  markdownUrl = { fg = c.faint },
  markdownListMarker = { fg = c.dim },
  markdownBlockquote = { fg = c.dim },
  ["@markup.heading"] = { fg = c.white, bold = true },
  ["@markup.strong"] = { fg = "#e0e0e0", bold = true },
  ["@markup.italic"] = { fg = c.bright, italic = true },
  ["@markup.raw"] = { fg = c.mid },
  ["@markup.link.label"] = { fg = c.soft, underline = true },
  ["@markup.link.url"] = { fg = c.faint },

  -- our own UI
  HintKey = { fg = c.bright },
  HintLabel = { fg = c.dim },
  HintGroup = { fg = c.faint },
  FinderPrompt = { fg = c.light },
  FinderSel = { fg = c.bright, bg = c.sel },
  FinderMatch = { fg = c.white, bold = true },
  FinderDim = { fg = "#5a5a5a" },
  ExplorerRoot = { fg = c.faint },
  ExplorerDir = { fg = c.soft },
  ExplorerFile = { fg = c.dim },
  ExplorerCursor = { fg = c.bright, bg = c.sel },
  DashLogo = { fg = c.mid },
  DashRow = { fg = c.mid },
  DashMenu = { fg = c.dim },
  DashSel = { fg = c.bright, bg = c.sel },
  StlN = { fg = c.ink, bg = c.light, bold = true },
  StlI = { fg = c.ink, bg = c.white, bold = true },
  StlV = { fg = c.ink, bg = c.mid, bold = true },
  StlDim = { fg = c.faint, bg = c.surf },
  StlPos = { fg = c.soft, bg = c.surf },
}

function M.setup()
  vim.cmd("highlight clear")
  vim.o.background = "dark"
  vim.g.colors_name = "mono"
  for name, spec in pairs(groups) do
    vim.api.nvim_set_hl(0, name, spec)
  end
end

return M
