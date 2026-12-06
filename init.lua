-- Minimal native Neovim config: no plugins, no plugin manager. Needs Neovim 0.10+.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Switch off bundled plugins we don't use (faster startup).
for _, p in ipairs({
  "netrw", "netrwPlugin", "netrwSettings", "netrwFileHandlers",
  "gzip", "zip", "zipPlugin", "tar", "tarPlugin",
  "2html_plugin", "tutor_mode_plugin", "getscript", "getscriptPlugin",
  "vimball", "vimballPlugin", "logiPat", "rrhelper",
}) do
  vim.g["loaded_" .. p] = 1
end

if vim.loader then vim.loader.enable() end

require("options")
vim.cmd("colorscheme mono")
require("statusline").setup()
require("keymaps")
require("hints").setup()
require("dashboard").setup()
