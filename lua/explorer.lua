-- Left sidebar file explorer (Space e).
--   j/k move   Enter or l open / expand   h collapse or go to parent
--   a new file (end with / for a folder)   d delete   r rename   R refresh   q close
local M = {}

local uv = vim.uv or vim.loop
local NS = vim.api.nvim_create_namespace("explorer")
local WIDTH = 26

M.expanded = {}
M.items = {}
M.root = nil
M.buf = nil

local function wset(win, name, value)
  vim.api.nvim_set_option_value(name, value, { scope = "local", win = win })
end

local function scan(dir)
  local out = {}
  local handle = uv.fs_scandir(dir)
  if not handle then return out end
  while true do
    local name, t = uv.fs_scandir_next(handle)
    if not name then break end
    if name ~= ".git" then
      local path = dir .. "/" .. name
      if t == "link" then
        local st = uv.fs_stat(path)
        t = st and st.type or "file"
      end
      out[#out + 1] = { name = name, path = path, dir = (t == "directory") }
    end
  end
  table.sort(out, function(a, b)
    if a.dir ~= b.dir then return a.dir end
    return a.name:lower() < b.name:lower()
  end)
  return out
end

local function walk(dir, depth, items)
  for _, e in ipairs(scan(dir)) do
    e.depth = depth
    items[#items + 1] = e
    if e.dir and M.expanded[e.path] then walk(e.path, depth + 1, items) end
  end
end

local function win_of_buf()
  if M.buf and vim.api.nvim_buf_is_valid(M.buf) then
    local w = vim.fn.bufwinid(M.buf)
    if w ~= -1 then return w end
  end
end

function M.render()
  local buf = M.buf
  if not (buf and vim.api.nvim_buf_is_valid(buf)) then return end
  local items = {}
  walk(M.root, 0, items)
  M.items = items
  local lines = { vim.fn.fnamemodify(M.root, ":~") }
  for _, e in ipairs(items) do
    local mark = "  "
    if e.dir then mark = M.expanded[e.path] and "▾ " or "▸ " end
    lines[#lines + 1] = string.rep("  ", e.depth) .. mark .. e.name .. (e.dir and "/" or "")
  end
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.api.nvim_buf_clear_namespace(buf, NS, 0, -1)
  vim.api.nvim_buf_set_extmark(buf, NS, 0, 0, { end_col = #lines[1], hl_group = "ExplorerRoot" })
  for i, e in ipairs(items) do
    vim.api.nvim_buf_set_extmark(buf, NS, i, 0, {
      end_col = #lines[i + 1],
      hl_group = e.dir and "ExplorerDir" or "ExplorerFile",
    })
  end
end

local function current()
  return M.items[vim.api.nvim_win_get_cursor(0)[1] - 1]
end

local function activate()
  local e = current()
  if not e then return end
  if e.dir then
    M.expanded[e.path] = not M.expanded[e.path] or nil
    M.render()
  else
    require("util").open(e.path)
  end
end

local function collapse()
  local e = current()
  if not e then return end
  if e.dir and M.expanded[e.path] then
    M.expanded[e.path] = nil
    M.render()
    return
  end
  local parent = vim.fs.dirname(e.path)
  for i, it in ipairs(M.items) do
    if it.path == parent then
      vim.api.nvim_win_set_cursor(0, { i + 1, 0 })
      return
    end
  end
end

local function target_dir(e)
  if not e then return M.root end
  if e.dir then return e.path end
  return vim.fs.dirname(e.path)
end

local function create()
  local base = target_dir(current()) .. "/"
  local name = vim.fn.input("New (end with / for a folder): ", base, "file")
  if name == "" or name == base then return end
  if name:sub(-1) == "/" then
    vim.fn.mkdir(name, "p")
  else
    vim.fn.mkdir(vim.fs.dirname(name), "p")
    vim.fn.writefile({}, name)
  end
  M.expanded[vim.fs.dirname((name:gsub("/$", "")))] = true
  M.render()
end

local function delete()
  local e = current()
  if not e then return end
  if vim.fn.confirm("Delete " .. e.name .. "?", "&Yes\n&No", 2) == 1 then
    vim.fn.delete(e.path, e.dir and "rf" or "")
    M.render()
  end
end

local function rename()
  local e = current()
  if not e then return end
  local new = vim.fn.input("Rename: ", e.path, "file")
  if new == "" or new == e.path then return end
  vim.fn.mkdir(vim.fs.dirname(new), "p")
  local ok, err = uv.fs_rename(e.path, new)
  if not ok then vim.notify(tostring(err), vim.log.levels.WARN) end
  M.render()
end

-- If closing a file leaves only the explorer on screen, quit instead of sitting in it.
local watching = false
local function watch()
  if watching then return end
  watching = true
  vim.api.nvim_create_autocmd("WinEnter", {
    group = vim.api.nvim_create_augroup("ExplorerAutoQuit", { clear = true }),
    callback = function()
      vim.schedule(function()
        local wins = {}
        for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
          if vim.api.nvim_win_get_config(w).relative == "" then wins[#wins + 1] = w end
        end
        if #wins == 1 and vim.bo[vim.api.nvim_win_get_buf(wins[1])].filetype == "explorer" then
          pcall(vim.cmd, "quit")
        end
      end)
    end,
  })
end

function M.close()
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(w)].filetype == "explorer" then
      pcall(vim.api.nvim_win_close, w, true)
    end
  end
end

function M.open()
  watch()
  M.root = vim.fn.getcwd()
  local file = vim.api.nvim_buf_get_name(0)

  -- expand the folders that lead to the current file
  if file ~= "" and file:sub(1, #M.root + 1) == M.root .. "/" then
    local p = vim.fs.dirname(file)
    while #p > #M.root do
      M.expanded[p] = true
      p = vim.fs.dirname(p)
    end
  end

  vim.cmd("topleft " .. WIDTH .. "vsplit")
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_win_set_buf(win, buf)
  M.buf = buf
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].filetype = "explorer"
  vim.bo[buf].modifiable = false
  for name, value in pairs({
    number = false, relativenumber = false, signcolumn = "no", wrap = false,
    cursorline = true, list = false, winfixwidth = true, foldcolumn = "0",
    winhighlight = "CursorLine:ExplorerCursor",
  }) do
    wset(win, name, value)
  end

  local function map(key, fn)
    vim.keymap.set("n", key, fn, { buffer = buf, nowait = true, silent = true })
  end
  map("<CR>", activate)
  map("l", activate)
  map("h", collapse)
  map("a", create)
  map("d", delete)
  map("r", rename)
  map("R", M.render)
  map("q", M.close)
  map("<Esc>", M.close)

  M.render()
  for i, it in ipairs(M.items) do
    if it.path == file then
      vim.api.nvim_win_set_cursor(win, { i + 1, 0 })
      break
    end
  end
end

function M.toggle()
  if win_of_buf() then M.close() else M.open() end
end

return M
