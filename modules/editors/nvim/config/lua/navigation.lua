local pack = require("pack")

-- Snacks: pickers, notifications, and utilities
local snacks = require("snacks")

snacks.setup({
  bigfile = { enabled = true },
  quickfile = { enabled = true },
  dashboard = { enabled = false },
  explorer = {
    enabled = true,
    replace_netrw = false, -- Let Oil handle directory buffers.
  },
  notifier = {
    enabled = true,
    style = "compact",
    timeout = 3000,
  },
  picker = { enabled = true },
  scroll = { enabled = true },
})

-- LSP progress is shown by lualine's lsp_status component.

-- Keep native selectors (including LSP code actions) in the same picker UI.
vim.ui.select = snacks.picker.select

local function map(lhs, callback, desc, mode)
  vim.keymap.set(mode or "n", lhs, callback, { silent = true, desc = desc })
end

-- Files and search.
map("<leader><space>", function()
  snacks.picker.smart()
end, "Smart find files")
map("<leader>f", function()
  snacks.picker.files()
end, "Find files")
map("<leader>e", function()
  snacks.explorer()
end, "File explorer")
map("<leader>?", function()
  snacks.picker()
end, "Browse pickers")
map("<leader>;", function()
  snacks.picker.resume()
end, "Resume last picker")
map("<leader>/", function()
  snacks.picker.grep()
end, "Grep")
map("<leader>b", function()
  snacks.picker.buffers()
end, "Buffers")
map("<leader>cs", function()
  snacks.picker.colorschemes()
end, "Colorschemes")
map("<leader>u", function()
  snacks.picker.undo()
end, "Undo history")
map("<leader>nh", function()
  snacks.notifier.show_history()
end, "Notification history")
map("<leader>nd", function()
  snacks.notifier.hide()
end, "Dismiss notifications")
map("<leader>s", function()
  snacks.picker.lsp_symbols()
end, "Document symbols")
map("<leader>S", function()
  snacks.picker.lsp_workspace_symbols()
end, "Workspace symbols")

-- LSP navigation through the same picker used everywhere else. grr, gri and
-- grt replace Neovim's default gr* maps so the whole gr* family stays intact.
map("gd", function()
  snacks.picker.lsp_definitions()
end, "LSP definitions")
map("gD", function()
  snacks.picker.lsp_declarations()
end, "LSP declarations")
map("grr", function()
  snacks.picker.lsp_references()
end, "LSP references")
map("gri", function()
  snacks.picker.lsp_implementations()
end, "LSP implementations")
map("grt", function()
  snacks.picker.lsp_type_definitions()
end, "LSP type definitions")
map("gy", function()
  snacks.picker.lsp_type_definitions()
end, "LSP type definitions")

-- Diagnostic picker equivalents for the old Trouble bindings.
map("<leader>xx", function()
  snacks.picker.diagnostics()
end, "Workspace diagnostics")
map("<leader>xX", function()
  snacks.picker.diagnostics_buffer()
end, "Buffer diagnostics")
map("<leader>xL", function()
  snacks.picker.loclist()
end, "Location list")
map("<leader>xQ", function()
  snacks.picker.qflist()
end, "Quickfix list")

-- Git and terminal utilities already used in the Lua configs.
map("<leader>gg", function()
  snacks.lazygit()
end, "Lazygit")
map("<leader>gf", function()
  snacks.lazygit.log_file()
end, "Lazygit file log")
map("<leader>gs", function()
  snacks.picker.git_status()
end, "Git status")
map("<leader>gd", function()
  snacks.picker.git_diff()
end, "Git diff")
map("<leader>gb", function()
  snacks.picker.git_branches()
end, "Git branches")
map("<M-t>", function()
  snacks.terminal()
end, "Toggle terminal", { "n", "t" })

-- File navigation and code outline
require("oil").setup({
  default_file_explorer = true,
  columns = { "icon" },
  win_options = {
    signcolumn = "yes:2",
  },
  view_options = {
    show_hidden = true,
    natural_order = "fast",
  },
})

require("oil-git-status").setup()

vim.keymap.set("n", "-", "<Cmd>Oil<CR>", {
  silent = true,
  desc = "Open parent directory in Oil",
})

local aerial_ready = false
vim.keymap.set("n", "<leader>a", function()
  if not aerial_ready then
    pack.load("aerial.nvim")
    require("aerial").setup()
    aerial_ready = true
  end
  require("aerial").toggle({ focus = false })
end, {
  silent = true,
  desc = "Toggle code outline",
})
