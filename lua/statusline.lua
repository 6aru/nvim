-- One thin global statusline: mode pill, file, filetype, line:col.
local M = {}

local names = {
  n = "NORMAL", i = "INSERT", v = "VISUAL", V = "V-LINE", ["\22"] = "V-BLOCK",
  c = "COMMAND", R = "REPLACE", t = "FIND", s = "SELECT", S = "SELECT",
}
local pill = { i = "StlI", v = "StlV", V = "StlV", ["\22"] = "StlV" }

function M.render()
  local m = vim.api.nvim_get_mode().mode:sub(1, 1)
  local ft = vim.bo.filetype
  local out = "%#" .. (pill[m] or "StlN") .. "# " .. (names[m] or "NORMAL") .. " %#StatusLine# "
  if ft == "explorer" then return out .. "explorer" end
  if ft == "dashboard" then return out end
  if vim.bo.buftype == "terminal" then return out .. "finder" end
  return out .. "%t%m%=%#StlDim#" .. ft .. "  %#StlPos#%l:%c "
end

function M.setup()
  vim.o.statusline = "%!v:lua.require'statusline'.render()"
end

return M
