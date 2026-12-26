local rb = require("rootbeer")

rb.packages({ "neovim", "tree-sitter", "zig", "lazygit", "uv" })
require("lib/rootbeer").link_config("editors/nvim", {
  { "init.lua", "nvim/init.lua" },
})
-- vim.pack updates this file. Seed it once and keep subsequent edits local.
rb.copy_file("modules/editors/nvim/config/nvim-pack-lock.json", "~/.config/nvim/nvim-pack-lock.json")
