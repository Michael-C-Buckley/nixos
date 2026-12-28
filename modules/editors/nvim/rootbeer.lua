local rb = require("rootbeer")

rb.packages({ "neovim", "tree-sitter", "zig", "lazygit", "uv" })
local files = {
  { "init.lua", "nvim/init.lua" },
  { "treesitter-parsers.json", "nvim/treesitter-parsers.json" },
}
for _, name in ipairs({
  "autocmds",
  "debugging",
  "diagnostics",
  "editing",
  "git",
  "keymaps",
  "lsp",
  "navigation",
  "options",
  "pack",
  "treesitter",
  "ui",
  "vscode_keymaps",
}) do
  local path = "lua/" .. name .. ".lua"
  table.insert(files, { path, "nvim/" .. path })
end
require("lib/rootbeer").link_config("editors/nvim", files)

-- vim.pack updates this file. Seed it once and keep subsequent edits local.
rb.copy_file("modules/editors/nvim/config/nvim-pack-lock.json", "~/.config/nvim/nvim-pack-lock.json")
