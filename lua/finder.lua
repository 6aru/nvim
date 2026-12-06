-- Floating fzf: Space f = files, Space / = live text search.
-- fzf is one tiny standalone program. It costs nothing until you press the key,
-- and it shows results while the file list is still being built, so it stays fast
-- even in big folders.
local M = {}

-- folders that are never worth searching (matters most when you start nvim in ~)
local SKIP = { ".git", "node_modules", ".cache", ".cargo", ".rustup", ".npm", ".mozilla", ".local/share" }

local FLAGS = table.concat({
  "--height=100%", "--border=none", "--no-preview", -- we draw the one box ourselves
  "--layout=reverse", "--no-separator", "--info=inline-right",
  "--prompt='> '", "--pointer='▌'",
  "--color=fg:#6a6a6a,fg+:#d8d8d8,bg:-1,bg+:#1a1a1a,hl:#f0f0f0,hl+:#f0f0f0,"
    .. "pointer:#b8b8b8,prompt:#b8b8b8,info:#4a4a4a,gutter:-1",
}, " ")

local function rg_globs()
  local t = {}
  for _, s in ipairs(SKIP) do t[#t + 1] = "-g '!" .. s .. "'" end
  return table.concat(t, " ")
end

local function find_cmd()
  local t = {}
  for _, s in ipairs(SKIP) do t[#t + 1] = "-not -path '*/" .. s .. "/*'" end
  return "find . -type f " .. table.concat(t, " ") .. " | sed 's|^\\./||'"
end

local function float(title)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  local width = math.max(40, math.min(72, vim.o.columns - 6))
  local height = math.max(8, math.min(16, vim.o.lines - 8))
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor", width = width, height = height,
    row = math.max(1, math.floor((vim.o.lines - height) / 3)),
    col = math.max(0, math.floor((vim.o.columns - width - 2) / 2)),
    style = "minimal", border = "rounded",
    title = " " .. title .. " ", title_pos = "center", zindex = 80,
  })
  vim.api.nvim_set_option_value("winhighlight", "NormalFloat:Normal,FloatBorder:FloatBorder", { win = win })
  return win
end

-- run `cmd` (it must end in fzf) inside a floating terminal, then hand the chosen line to on_choice
local function run(title, cmd, on_choice, cleanup)
  if vim.fn.executable("fzf") ~= 1 then
    return vim.notify("The finder needs fzf: sudo apt install fzf", vim.log.levels.WARN)
  end
  local out = vim.fn.tempname()
  local win = float(title)
  vim.fn.termopen({ "sh", "-c", cmd .. " > " .. vim.fn.shellescape(out) }, {
    -- plain sh for fzf's reload commands, and ignore any fzf settings from the shell
    -- (a global --border or --preview there is what makes a box inside a box)
    env = { SHELL = "/bin/sh", FZF_DEFAULT_OPTS = "", FZF_DEFAULT_OPTS_FILE = "" },
    on_exit = function()
      if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
      vim.cmd("stopinsert")
      local f = io.open(out)
      local line = f and f:read("l")
      if f then f:close() end
      os.remove(out)
      if cleanup then cleanup() end
      if line and line ~= "" then on_choice(line) end
    end,
  })
  vim.cmd("startinsert")
end

function M.files()
  local source = vim.fn.executable("rg") == 1 and ("rg --files --hidden " .. rg_globs()) or find_cmd()
  run("files", source .. " | fzf " .. FLAGS, function(line)
    require("util").open(line)
  end)
end

-- search the words in the file you are editing (includes unsaved changes)
function M.lines()
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].buftype ~= "" then
    return vim.notify("Nothing to search in this window", vim.log.levels.WARN)
  end
  local src = vim.fn.tempname()
  local numbered = {}
  for i, l in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do numbered[i] = i .. ":" .. l end
  vim.fn.writefile(numbered, src)
  run("this file", "cat " .. vim.fn.shellescape(src) .. " | fzf --exact --delimiter : --nth 2.. " .. FLAGS,
    function(line)
      local n = tonumber(line:match("^(%d+):"))
      if n then
        pcall(vim.api.nvim_win_set_cursor, 0, { n, 0 })
        pcall(vim.cmd, "normal! zz")
      end
    end,
    function() os.remove(src) end)
end

function M.grep()
  if vim.fn.executable("rg") ~= 1 then
    return vim.notify("Text search needs ripgrep (rg)", vim.log.levels.WARN)
  end
  local reload = "rg --vimgrep --smart-case --fixed-strings --hidden --max-columns 200 --max-count 5 "
    .. rg_globs() .. " -- {q} || true"
  local cmd = 'true | fzf --disabled --bind "change:reload:' .. reload .. '" ' .. FLAGS
  run("search", cmd, function(line)
    local file, lnum = line:match("^(.-):(%d+):%d+:")
    if file then require("util").open(file, tonumber(lnum)) end
  end)
end

return M
