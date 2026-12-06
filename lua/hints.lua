-- <Space> leader menu: press Space, pause, and a hint popup lists every key.
-- Works in normal and visual mode. Nothing here touches insert mode.
local M = {}

local uv = vim.uv or vim.loop
local NS = vim.api.nvim_create_namespace("hints")
local DELAY = 350 -- ms of waiting before the popup appears
local COLW = 21

---------------------------------------------------------------- helpers
local function is_visual()
  local m = vim.fn.mode()
  return m == "v" or m == "V" or m == "\22"
end

local function leave_visual()
  if is_visual() then vim.cmd("normal! \27") end
end

local function try(c)
  local ok, err = pcall(vim.cmd, c)
  if not ok then vim.notify(tostring(err), vim.log.levels.WARN) end
end

local function feed(keys, remap)
  vim.api.nvim_feedkeys(vim.keycode(keys), remap and "m" or "n", false)
end

-- wrap an action that ignores the visual selection
local function plain(fn)
  return function(visual)
    if visual then leave_visual() end
    fn()
  end
end

-- line action that works on the current line or on the selected lines
local function lineop(n_cmd, x_cmd, reselect)
  return function(visual)
    if visual then
      leave_visual()
      try("'<,'>" .. x_cmd)
      if reselect then pcall(vim.cmd, "normal! gv") end
    else
      try(n_cmd)
    end
  end
end

local function close_buffer()
  local buf = vim.api.nvim_get_current_buf()
  local ft = vim.bo[buf].filetype
  if ft == "explorer" then return require("explorer").close() end
  if ft == "dashboard" then return end
  if vim.bo[buf].modified then
    return vim.notify("Unsaved changes: save with Space w first", vim.log.levels.WARN)
  end
  if #vim.fn.getbufinfo({ buflisted = 1 }) <= 1 then
    require("dashboard").open()
  else
    vim.cmd("bprevious")
  end
  if vim.api.nvim_buf_is_valid(buf) then pcall(vim.api.nvim_buf_delete, buf, {}) end
end

-- new file in this window or in a vertical / horizontal split
local function new_file(cmd, blank)
  vim.api.nvim_set_current_win(require("util").main_win())
  local name = vim.fn.input({ prompt = "New file (Enter for blank): ", completion = "file", cancelreturn = "\27cancel" })
  if name == "\27cancel" then return end
  if name == "" then
    try(blank)
  else
    try(cmd .. " " .. vim.fn.fnameescape(name))
  end
end

---------------------------------------------------------------- menu data
-- item = { key, label, fn(visual), show = "shown key", hidden = true, sub = submenu }
local newmenu = {
  columns = { { { title = "new file", items = {
    { "n", "here", plain(function() new_file("edit", "enew") end) },
    { "v", "vertical split", plain(function() new_file("vsplit", "vnew") end) },
    { "h", "horizontal split", plain(function() new_file("split", "new") end) },
  } } } },
}

local splits = {
  columns = { { { title = "splits", items = {
    { "v", "vertical", plain(function() try("vsplit") end) },
    { "h", "horizontal", plain(function() try("split") end) },
    { "c", "close split", plain(function() try("close") end) },
    { "o", "only this", plain(function() try("only") end) },
    { "=", "equalize", plain(function() vim.cmd("wincmd =") end) },
    { "<Left>", "move", plain(function() vim.cmd("wincmd h") end), show = "←↓↑→" },
    { "<Down>", "", plain(function() vim.cmd("wincmd j") end), hidden = true },
    { "<Up>", "", plain(function() vim.cmd("wincmd k") end), hidden = true },
    { "<Right>", "", plain(function() vim.cmd("wincmd l") end), hidden = true },
  } } } },
}

M.menu = {
  columns = {
    {
      { title = "files", items = {
        { "f", "find file", plain(function() require("finder").files() end) },
        { "e", "explorer", plain(function() require("explorer").toggle() end) },
        { "n", "new file", nil, sub = newmenu },
        { "w", "save", plain(function() try("write") end) },
        { "b", "close buffer", plain(close_buffer) },
        { "/", "find in file", plain(function() require("finder").lines() end) },
        { "g", "find in project", plain(function() require("finder").grep() end) },
        { "q", "quit", plain(function() try("quit") end) },
        { "<Space>", "last file", plain(function() try("edit #") end), hidden = true },
      } },
      { title = "windows", items = {
        { "s", "splits", nil, sub = splits },
      } },
      { title = "clipboard", items = {
        { "y", "copy", function(v) feed(v and '"+y' or '"+yy') end },
        { "p", "paste", function() feed('"+p') end },
        { "x", "cut", function(v) feed(v and '"+d' or '"+dd') end },
        { "a", "select all", function() feed("ggVG") end },
      } },
    },
    {
      { title = "lines", items = {
        { "c", "comment", function(v) feed(v and "gc" or "gcc", true) end },
        { "u", "undo", function() leave_visual(); try("undo") end },
        { "r", "redo", function() leave_visual(); try("redo") end },
        { "d", "duplicate", lineop("copy .", "copy '>", false) },
        { "D", "delete line", lineop("delete _", "delete _", false) },
        { "k", "move up", lineop("move .-2", "move '<-2", true) },
        { "j", "move down", lineop("move .+1", "move '>+1", true) },
        { "J", "join lines", function(v) if v then feed("J") else try("join") end end },
        { "i", "indent", lineop(">", ">", true) },
        { "I", "un-indent", lineop("<", "<", true) },
      } },
    },
  },
}

---------------------------------------------------------------- popup
local function dw(s)
  return vim.fn.strdisplaywidth(s)
end

local function cell(row)
  if row.title then
    return row.title, { { 0, #row.title, "HintGroup" } }
  end
  if row.key then
    local pad = string.rep(" ", math.max(1, 3 - dw(row.key)))
    local label = row.label .. (row.sub and " +" or "")
    local from = #row.key + #pad
    return row.key .. pad .. label, { { 0, #row.key, "HintKey" }, { from, from + #label, "HintLabel" } }
  end
  return "", {}
end

local function build(menu)
  local cols = {}
  for ci, col in ipairs(menu.columns) do
    local rows = {}
    for gi, g in ipairs(col) do
      if gi > 1 then rows[#rows + 1] = {} end
      rows[#rows + 1] = { title = g.title }
      for _, it in ipairs(g.items) do
        if not it.hidden then
          rows[#rows + 1] = { key = it.show or it[1], label = it[2], sub = it.sub ~= nil }
        end
      end
    end
    cols[ci] = rows
  end
  local height = 0
  for _, rows in ipairs(cols) do height = math.max(height, #rows) end
  local lines, marks = {}, {}
  for r = 1, height do
    local line = " "
    for ci, rows in ipairs(cols) do
      local text, ms = cell(rows[r] or {})
      for _, m in ipairs(ms) do
        marks[#marks + 1] = { r - 1, #line + m[1], #line + m[2], m[3] }
      end
      line = line .. text .. string.rep(" ", math.max(0, COLW - dw(text)))
      if ci < #cols then line = line .. "  " end
    end
    lines[r] = line
  end
  return lines, marks, #cols * COLW + (#cols - 1) * 2 + 2, height
end

local function show(menu)
  local lines, marks, width, height = build(menu)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  for _, m in ipairs(marks) do
    vim.api.nvim_buf_set_extmark(buf, NS, m[1], m[2], { end_col = m[3], hl_group = m[4] })
  end
  return vim.api.nvim_open_win(buf, false, {
    relative = "editor", anchor = "SE",
    width = math.min(width, vim.o.columns - 4),
    height = math.max(1, math.min(height, vim.o.lines - 6)),
    row = vim.o.lines - vim.o.cmdheight - 1,
    col = vim.o.columns - 1,
    style = "minimal", border = "rounded", focusable = false, zindex = 60,
  })
end

local function find(menu, ch)
  for _, col in ipairs(menu.columns) do
    for _, g in ipairs(col) do
      for _, it in ipairs(g.items) do
        if vim.keycode(it[1]) == ch then return it end
      end
    end
  end
end

local function run(menu, visual, shown)
  local win
  local done = false
  local timer = uv.new_timer()
  local function reveal()
    if done or win then return end
    win = show(menu)
    vim.cmd("redraw")
  end
  if shown then
    reveal()
  else
    timer:start(DELAY, 0, vim.schedule_wrap(reveal))
  end
  local ok, ch = pcall(vim.fn.getcharstr)
  done = true
  timer:stop()
  timer:close()
  if win and vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
  if not ok or ch == "\27" then return end
  local item = find(menu, ch)
  if not item then return end
  if item.sub then return run(item.sub, visual, true) end
  local action = item[3]
  if action then action(visual) end
end

function M.open()
  run(M.menu, is_visual(), false)
  pcall(vim.cmd, "redraw")
end

function M.setup()
  vim.keymap.set({ "n", "x" }, "<Space>", M.open, { silent = true, desc = "leader menu" })
end

return M
