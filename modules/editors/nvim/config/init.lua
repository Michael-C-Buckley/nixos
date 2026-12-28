vim.loader.enable()
vim.g.mapleader = " "
vim.g.maplocalleader = " "

if vim.g.vscode then
  require("vscode_keymaps")
  return
end

require("options")
require("pack")
require("ui")
require("editing")
require("navigation")
require("git")
require("debugging")
require("keymaps")
require("autocmds")
require("diagnostics")
require("lsp")
require("treesitter")
