<div align="center">

![nvim Stack](https://img.shields.io/badge/Minimal%20%20Native%20%20Neovim%20%20config%20%20-000000?style=for-the-badge&labelColor=ffffff&color=000000)
  <a href="https://neovim.io/"><img src="https://img.shields.io/badge/Neovim-0.10-ffffff?style=for-the-badge&logo=neovim&logoColor=181818&labelColor=000000&color=ffffff" alt="Neovim"></a>
  <a href="https://github.com/6aru/nvim/stargazers"><img src="https://img.shields.io/github/stars/6aru/nvim?style=for-the-badge&labelColor=000000&color=ffffff" alt="Stars"></a>
  <a href="https://github.com/6aru/nvim/network/members"><img src="https://img.shields.io/github/forks/6aru/nvim?style=for-the-badge&labelColor=000000&color=ffffff" alt="Forks"></a>


No plugins, no plugin manager. Near-black monochrome, soft grey highlights, one thin statusline.
Needs Neovim 0.10 or newer (`nvim --version`).

    
  ![](https://github.com/user-attachments/assets/c7dfa694-a4a1-4e73-9baa-88f0d275a40a)

![nvim Stack](https://img.shields.io/badge/no%20plugins%20%C2%B7%20no%20plugin%20manager%20%C2%B7%20gnome-gray-black%20%C2%B7%20one%20thin%20statusline%20%C2%B7%20need%20neovim%200.10%20or%20newer-000000?style=for-the-badge&labelColor=000000&color=ffffff)

</div>

## Install (Debian)
```bash
sudo apt install neovim fzf ripgrep xclip # xclip = system clipboard on X11 
```
```bash
mv ~/.config/nvim ~/.config/nvim.bak # only if you already have a config
```

## Clone this repo into place

```bash
git clone https://github.com/6aru/nvim.git ~/.config/nvim
```

## Launch Neovim

```bash
nvim
```

`fzf` is the finder (a tiny program that only runs when you press `Space f` or `Space /`).
`ripgrep` lists files fast and powers text search; without it `Space f` falls back to `find`
and `Space /` falls back to searching the current file. Without `xclip` (or `wl-clipboard` on Wayland)
copy, paste and cut through the system clipboard won't work.

## Files

    init.lua                  entry point
    colors/mono.lua           registers the colorscheme
    lua/options.lua           settings
    lua/colors.lua            the monochrome theme
    lua/statusline.lua        thin global statusline
    lua/keymaps.lua           Ctrl-h/j/k/l between windows, keep selection when indenting
    lua/hints.lua             the Space menu and its popup
    lua/finder.lua            floating fuzzy finder (files and text search)
    lua/explorer.lua          left sidebar file explorer
    lua/dashboard.lua         startup screen
    lua/util.lua              helper: open a file in the main window
    after/ftplugin/markdown.lua   light markdown styling (loads only for .md)

## Keys

Dashboard: `1`-`4` recent file, `f` find, `e` explorer, `q` quit, or `j`/`k`/arrows + Enter.

Press `Space` in normal or visual mode and pause for the popup:

    files      f find file   e explorer   n new file +   w save   b close buffer   q quit
               / find words in this file   g find words in the whole project
    new file   n here   v in a vertical split   h in a horizontal split (type a name, or Enter for blank)
    windows    s splits: v vertical  h horizontal  c close  o only  = equalize  arrows move
    clipboard  y copy   p paste   x cut   a select all
    lines      c comment  u undo  r redo  d duplicate  D delete line
               k move up  j move down  J join  i indent  I un-indent
    Space Space   jump back to the last file

The line keys work on the current line, or on every selected line in visual mode.

Finder (fzf): type to filter, Ctrl-j/Ctrl-k or arrows move, Enter opens, Esc closes.
It searches the folder you started nvim in, so start it inside a project rather than in ~.
Explorer: j/k move, Enter or l open/expand, h collapse, a new, d delete, r rename, R refresh, q close.
Background: transparent (uses your terminal's colour). For solid pure black set `TRANSPARENT = false` at the top of lua/colors.lua.
Quitting: closing the last file also quits Neovim, even if the explorer is still open.
Markdown: long lines wrap, markup like `**bold**` is hidden except on the cursor line.
