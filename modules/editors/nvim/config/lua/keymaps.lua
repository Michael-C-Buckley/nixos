local function map(mode, lhs, rhs, opts)
  opts = opts or {}
  opts.silent = opts.silent ~= false
  vim.keymap.set(mode, lhs, rhs, opts)
end

local all_modes = { "n", "i", "v", "c", "t", "o", "x", "s" }
local active_modes = { "n", "i", "v", "t" }

-- Save and quit.
map("n", "<leader>w", "<Cmd>write<CR>", { desc = "Save" })
map("n", "<leader>qq", "<Cmd>quit<CR>", { desc = "Quit" })
map("n", "<Esc>", "<Cmd>nohlsearch<CR>")
map(all_modes, "<F1>", "<Nop>")
map(active_modes, "<C-s>", "<Cmd>write<CR>", { desc = "Save" })

-- Buffers and windows.
map(active_modes, "<M-,>", "<Cmd>bprevious<CR>", { desc = "Previous buffer" })
map(active_modes, "<M-.>", "<Cmd>bnext<CR>", { desc = "Next buffer" })
map(active_modes, "<M-w>", "<Cmd>bdelete<CR>", { desc = "Delete buffer" })
map(active_modes, "<M-a>", "<Cmd>wincmd w<CR>", { desc = "Next window" })
map(active_modes, "<M-v>", "<Cmd>vsplit<CR>", { desc = "Vertical split" })
map("n", "<leader>,", "<Cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Editing helpers.
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })
map({ "n", "x" }, "<leader>p", '"+p', { desc = "Paste from system clipboard" })
map("x", "p", '"_dP', { desc = "Paste without replacing yank" })
map("x", "<", "<gv", { desc = "Indent left and reselect" })
map("x", ">", ">gv", { desc = "Indent right and reselect" })
map("x", "J", ":move '>+1<CR>gv=gv", { desc = "Move selection down" })
map("x", "K", ":move '<-2<CR>gv=gv", { desc = "Move selection up" })
map("i", "<A-t>", "<C-v><Tab>", { desc = "Insert literal tab" })
-- Native commenting (gc / gcc).
map("n", "<C-/>", "gcc", { remap = true, desc = "Toggle comment" })
map("x", "<C-/>", "gc", { remap = true, desc = "Toggle comment" })

-- diagnostics.lua configures the float for Neovim's ]d and [d mappings.
map("n", "<leader>xd", vim.diagnostic.open_float, { desc = "Line diagnostics" })

map("t", "<Esc>", [[<C-\><C-n>]], { desc = "Terminal normal mode" })

-- Key hints: mini.clue lists the next keys after a trigger. It has no timeout,
-- so a mapping must not also be the prefix of a longer one.
local miniclue = require("mini.clue")

miniclue.setup({
  triggers = {
    { mode = "n", keys = "<Leader>" },
    { mode = "x", keys = "<Leader>" },
    { mode = "n", keys = "g" },
    { mode = "x", keys = "g" },
    { mode = "n", keys = "[" },
    { mode = "n", keys = "]" },
    { mode = "n", keys = "<C-w>" },
    { mode = "n", keys = "z" },
    { mode = "x", keys = "z" },
    { mode = "n", keys = "'" },
    { mode = "n", keys = "`" },
    { mode = "x", keys = "'" },
    { mode = "x", keys = "`" },
    { mode = "n", keys = '"' },
    { mode = "x", keys = '"' },
    { mode = "i", keys = "<C-r>" },
    { mode = "c", keys = "<C-r>" },
    { mode = "i", keys = "<C-x>" },
  },
  clues = {
    { mode = "n", keys = "<Leader>c", desc = "+Code" },
    { mode = "x", keys = "<Leader>c", desc = "+Code" },
    { mode = "n", keys = "<Leader>d", desc = "+Debug" },
    { mode = "x", keys = "<Leader>d", desc = "+Debug" },
    { mode = "n", keys = "<Leader>g", desc = "+Git" },
    { mode = "n", keys = "<Leader>h", desc = "+Hunks" },
    { mode = "x", keys = "<Leader>h", desc = "+Hunks" },
    { mode = "n", keys = "<Leader>n", desc = "+Notifications" },
    { mode = "n", keys = "<Leader>q", desc = "+Quit" },
    { mode = "n", keys = "<Leader>x", desc = "+Lists and diagnostics" },
    miniclue.gen_clues.builtin_completion(),
    miniclue.gen_clues.g(),
    miniclue.gen_clues.marks(),
    miniclue.gen_clues.registers(),
    miniclue.gen_clues.square_brackets(),
    miniclue.gen_clues.windows(),
    miniclue.gen_clues.z(),
  },
  window = {
    delay = 300, -- Same as timeoutlen.
  },
})
