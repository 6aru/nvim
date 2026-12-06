local M = {}

local function is_side(buf)
  return vim.bo[buf].filetype == "explorer"
end

-- The window files should open in: the current one, unless it is the explorer.
function M.main_win()
  local cur = vim.api.nvim_get_current_win()
  if not is_side(vim.api.nvim_win_get_buf(cur)) then return cur end
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(w).relative == "" and not is_side(vim.api.nvim_win_get_buf(w)) then
      return w
    end
  end
  vim.cmd("rightbelow vsplit")
  return vim.api.nvim_get_current_win()
end

function M.open(path, line)
  vim.api.nvim_set_current_win(M.main_win())
  local ok, err = pcall(vim.cmd, "edit " .. vim.fn.fnameescape(path))
  if not ok then
    vim.notify(tostring(err), vim.log.levels.WARN)
    return
  end
  if line then pcall(vim.api.nvim_win_set_cursor, 0, { line, 0 }) end
end

return M
