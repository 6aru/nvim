-- Gnome-ish gray-on-black: the classic Gnome Terminal colors, matched to your kitty theme.
local M = {}

-- true: use the terminal's own background (pure black in your theme).
-- false: paint a solid #000000 inside Neovim.
local TRANSPARENT = true
local BG = TRANSPARENT and "NONE" or "#000000"

local c = {
  bg = BG, bg2 = BG, surf = BG, ink = "#000000",
  -- greys
  line = "#101010", sel = "#1e1e1e", border = "#3a3a3a", sep = "#1e1e1e",
  ln = "#3d3d3d", faint = "#5d5d5d", dim = "#777777", fg = "#aaaaaa",
  light = "#cfcfcf", white = "#ffffff",
  -- the 16 terminal colors (normal / bright)
  red = "#c01c28", bred = "#f66151",
  green = "#26a269", bgreen = "#33d17a",
  yellow = "#a2734c", byellow = "#e9ad0c",
  blue = "#12488b", bblue = "#2a7bde",
  purple = "#a347ba", bpurple = "#c061cb",
  cyan = "#2aa1b3", bcyan = "#33c7de",
  -- kitty selection
  select = "#b4d5ff",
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
  EndOfBuffer = { fg = c.sel },
  NonText = { fg = c.sel },
  Whitespace = { fg = c.sel },
  SpecialKey = { fg = c.sel },
  Visual = { fg = c.ink, bg = c.select },
  Search = { fg = c.ink, bg = c.yellow },
  IncSearch = { fg = c.ink, bg = c.byellow },
  CurSearch = { fg = c.ink, bg = c.byellow },
  MatchParen = { fg = c.white, bold = true, underline = true },
  Pmenu = { fg = c.fg, bg = "#111111" },
  PmenuSel = { fg = c.white, bg = c.sel },
  StatusLine = { fg = c.dim, bg = c.surf },
  StatusLineNC = { fg = c.faint, bg = c.surf },
  WinSeparator = { fg = c.sep, bg = c.bg },
  VertSplit = { fg = c.sep, bg = c.bg },
  MsgArea = { fg = c.dim },
  ErrorMsg = { fg = c.bred, bold = true },
  WarningMsg = { fg = c.byellow },
  ModeMsg = { fg = c.dim },
  MoreMsg = { fg = c.bgreen },
  Question = { fg = c.bgreen },
  Title = { fg = c.white, bold = true },
  Directory = { fg = c.bblue },
  Folded = { fg = c.faint, bg = c.line },
  ColorColumn = { bg = c.line },
  Conceal = { fg = c.faint },
  SpellBad = { undercurl = true, sp = c.bred },
  QuickFixLine = { bg = c.sel },
  DiffAdd = { bg = "#10281c" },
  DiffChange = { bg = "#14202f" },
  DiffDelete = { fg = c.red, bg = "#2a1214" },
  DiffText = { bg = "#243a58" },

  -- syntax (also covers treesitter groups through their default links)
  Comment = { fg = c.faint, italic = true },
  Constant = { fg = c.byellow },
  String = { fg = c.green },
  Character = { fg = c.green },
  Number = { fg = c.byellow },
  Boolean = { fg = c.byellow },
  Float = { fg = c.byellow },
  Identifier = { fg = c.fg },
  Function = { fg = c.bblue },
  Statement = { fg = c.bpurple },
  Conditional = { link = "Statement" },
  Repeat = { link = "Statement" },
  Label = { link = "Statement" },
  Operator = { fg = c.light },
  Keyword = { link = "Statement" },
  Exception = { link = "Statement" },
  PreProc = { fg = c.purple },
  Include = { link = "PreProc" },
  Define = { link = "PreProc" },
  Macro = { link = "PreProc" },
  PreCondit = { link = "PreProc" },
  Type = { fg = c.cyan },
  StorageClass = { link = "Type" },
  Structure = { link = "Type" },
  Typedef = { link = "Type" },
  Special = { fg = c.bcyan },
  SpecialChar = { link = "Special" },
  Tag = { link = "Special" },
  Delimiter = { fg = c.dim },
  SpecialComment = { link = "Special" },
  Debug = { link = "Special" },
  Underlined = { underline = true },
  Error = { fg = c.bred },
  Todo = { fg = c.byellow, bold = true },

  -- markdown (regex syntax and treesitter)
  markdownH1 = { fg = c.bblue, bold = true },
  markdownH2 = { fg = c.bblue, bold = true },
  markdownH3 = { fg = c.bblue, bold = true },
  markdownH4 = { fg = c.bcyan, bold = true },
  markdownH5 = { fg = c.bcyan, bold = true },
  markdownH6 = { fg = c.bcyan, bold = true },
  markdownHeadingDelimiter = { fg = c.faint },
  markdownBold = { fg = c.white, bold = true },
  markdownItalic = { fg = c.light, italic = true },
  markdownBoldItalic = { fg = c.white, bold = true, italic = true },
  markdownCode = { fg = c.byellow, bg = "#111111" },
  markdownCodeBlock = { fg = c.byellow },
  markdownCodeDelimiter = { fg = c.faint },
  markdownLinkText = { fg = c.bcyan, underline = true },
  markdownUrl = { fg = c.faint },
  markdownListMarker = { fg = c.purple },
  markdownBlockquote = { fg = c.dim },
  ["@markup.heading"] = { fg = c.bblue, bold = true },
  ["@markup.strong"] = { fg = c.white, bold = true },
  ["@markup.italic"] = { fg = c.light, italic = true },
  ["@markup.raw"] = { fg = c.byellow },
  ["@markup.link.label"] = { fg = c.bcyan, underline = true },
  ["@markup.link.url"] = { fg = c.faint },

  -- our own UI
  HintKey = { fg = c.bblue },
  HintLabel = { fg = c.dim },
  HintGroup = { fg = c.faint },
  ExplorerRoot = { fg = c.faint },
  ExplorerDir = { fg = c.bblue },
  ExplorerFile = { fg = c.dim },
  ExplorerCursor = { fg = c.white, bg = c.sel },
  DashLogo = { fg = c.bblue },
  DashRow = { fg = c.fg },
  DashMenu = { fg = c.dim },
  DashSel = { fg = c.white, bg = c.sel },
  StlN = { fg = c.ink, bg = c.light, bold = true },
  StlI = { fg = c.ink, bg = c.bgreen, bold = true },
  StlV = { fg = c.ink, bg = c.bpurple, bold = true },
  StlDim = { fg = c.faint, bg = c.surf },
  StlPos = { fg = c.fg, bg = c.surf },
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
