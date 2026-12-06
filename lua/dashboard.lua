-- Bare startup screen: logo, recent files, three actions.
-- 1-4 / f / e / q jump straight there; j/k or arrows + Enter also work.
local M = {}

local NS = vim.api.nvim_create_namespace("dashboard")
local LOGO = { "█▄ █ █ █ █ █▀▄▀█", "█ ▀█ ▀▄▀ █ █ ▀ █" }
local W = 28

M.buf = nil
M.items = {}
M.sel = 1

local function dw(s)
  return vim.fn.strdisplaywidth(s)
end

local function row_text(label, key)
  if dw(label) > W - 4 then label = vim.fn.strcharpart(label, 0, W - 5) .. "…" end
  return label .. string.rep(" ", math.max(1, W - dw(label) - dw(key))) .. key
end

local function recents()
  local out = {}
  for _, f in ipairs(vim.v.oldfiles) do
    if vim.fn.filereadable(f) == 1 and not f:find("/%.git/") then out[#out + 1] = f end
    if #out == 4 then break end
  end
  return out
end

local function wset(win, name, value)
  vim.api.nvim_set_option_value(name, value, { scope = "local", win = win })
end

function M.render()
  local buf = M.buf
  if not (buf and vim.api.nvim_buf_is_valid(buf)) then return end
  local win = vim.fn.bufwinid(buf)
  if win == -1 then return end
  local width = vim.api.nvim_win_get_width(win)
  local height = vim.api.nvim_win_get_height(win)
  local pad = string.rep(" ", math.max(0, math.floor((width - W) / 2)))
  local logo_pad = string.rep(" ", math.max(0, math.floor((width - dw(LOGO[1])) / 2)))

  local rows = {} -- { text, hl, item }
  for _, l in ipairs(LOGO) do rows[#rows + 1] = { logo_pad .. l, "DashLogo" } end
  rows[#rows + 1] = { "" }
  local last_recent = 0
  for i, it in ipairs(M.items) do
    if it.path then last_recent = i end
  end
  for i, it in ipairs(M.items) do
    if i == last_recent + 1 and last_recent > 0 then rows[#rows + 1] = { "" } end
    local hl = it.path and "DashRow" or "DashMenu"
    if i == M.sel then hl = "DashSel" end
    rows[#rows + 1] = { pad .. row_text(it.label, it.key), hl, i }
  end

  local top = math.max(0, math.floor((height - #rows) / 2) - 1)
  local lines = {}
  for _ = 1, top do lines[#lines + 1] = "" end
  local sel_line = 1
  for _, r in ipairs(rows) do
    lines[#lines + 1] = r[1]
    if r[3] == M.sel then sel_line = #lines end
  end

  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.api.nvim_buf_clear_namespace(buf, NS, 0, -1)
  for i, r in ipairs(rows) do
    if r[2] and r[1] ~= "" then
      local start = #(r[1]:match("^ *"))
      vim.api.nvim_buf_set_extmark(buf, NS, top + i - 1, start, { end_col = #r[1], hl_group = r[2] })
    end
  end
  pcall(vim.api.nvim_win_set_cursor, win, { sel_line, 0 })
end

local function activate(it)
  if it.path then
    require("util").open(it.path)
  else
    it.fn()
  end
end

local function move(delta)
  M.sel = math.min(#M.items, math.max(1, M.sel + delta))
  M.render()
end

function M.open(wipe_old)
  local win = vim.api.nvim_get_current_win()
  local old = vim.api.nvim_win_get_buf(win)
  local buf = vim.api.nvim_create_buf(false, true)
  if wipe_old and vim.api.nvim_buf_is_valid(old) then vim.bo[old].bufhidden = "wipe" end
  vim.api.nvim_win_set_buf(win, buf)
  M.buf = buf
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].buflisted = false
  vim.bo[buf].filetype = "dashboard"
  vim.bo[buf].modifiable = false
  for name, value in pairs({
    number = false, relativenumber = false, signcolumn = "no", cursorline = false,
    wrap = false, list = false, colorcolumn = "",
  }) do
    wset(win, name, value)
  end

  M.items = {}
  for i, f in ipairs(recents()) do
    M.items[#M.items + 1] = { label = vim.fn.fnamemodify(f, ":t"), key = tostring(i), path = f }
  end
  M.items[#M.items + 1] = { label = "find file", key = "f", fn = function() require("finder").files() end }
  M.items[#M.items + 1] = { label = "explorer", key = "e", fn = function() require("explorer").toggle() end }
  M.items[#M.items + 1] = { label = "quit", key = "q", fn = function() vim.cmd("quit") end }
  M.sel = 1

  local function map(key, fn)
    vim.keymap.set("n", key, fn, { buffer = buf, nowait = true, silent = true })
  end
  for _, it in ipairs(M.items) do
    map(it.key, function() activate(it) end)
  end
  map("<CR>", function() activate(M.items[M.sel]) end)
  for _, k in ipairs({ "j", "<Down>", "<C-n>" }) do map(k, function() move(1) end) end
  for _, k in ipairs({ "k", "<Up>", "<C-p>" }) do map(k, function() move(-1) end) end

  vim.api.nvim_create_autocmd({ "VimResized", "WinResized" }, {
    group = vim.api.nvim_create_augroup("DashboardResize", { clear = true }),
    callback = function()
      if not (M.buf and vim.api.nvim_buf_is_valid(M.buf)) then return true end
      M.render()
    end,
  })
  M.render()
end

function M.setup()
  vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
      if vim.fn.argc() == 0 then
        local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
        if vim.api.nvim_buf_get_name(0) == "" and #lines <= 1 and (lines[1] or "") == "" then
          M.open(true)
        end
      elseif vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
        vim.cmd("cd " .. vim.fn.fnameescape(vim.fn.argv(0)))
        M.open(true)
        require("explorer").open()
      end
    end,
  })
end

return M
