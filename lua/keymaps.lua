-- Everything under <Space> lives in hints.lua; these are the few plain keys.
local map = vim.keymap.set

map("n", "<Esc>", "<Cmd>nohlsearch<CR>", { silent = true, desc = "clear search highlight" })

-- move between windows (also jumps between the explorer and the editor)
for _, k in ipairs({ "h", "j", "k", "l" }) do
  map("n", "<C-" .. k .. ">", "<C-w>" .. k, { silent = true, desc = "go to window " .. k })
end

-- keep the selection after indenting
map("x", "<", "<gv", { silent = true })
map("x", ">", ">gv", { silent = true })
