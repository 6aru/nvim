local o = vim.opt

o.number = true
o.relativenumber = false
o.signcolumn = "no"
o.cursorline = true
o.laststatus = 3 -- one global statusline
o.showmode = false -- the statusline shows the mode
o.ruler = false
o.termguicolors = true
o.wrap = false
o.scrolloff = 4
o.sidescrolloff = 8
o.splitright = true
o.splitbelow = true
o.pumheight = 10
o.mouse = "a"

o.ignorecase = true
o.smartcase = true

o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.softtabstop = 2
o.smartindent = true

o.undofile = true
o.swapfile = false
o.updatetime = 250
o.timeoutlen = 500
o.synmaxcol = 240

o.shortmess:append("Ic") -- no intro screen (we have our own dashboard)
