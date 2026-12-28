local rb = require("rootbeer")
local lib = require("lib/rootbeer")

rb.package("zsh")
rb.link_file("modules/shells/zsh/config/zshenv", "~/.zshenv")
lib.link_config("shells/zsh", {
  { "zshenv", "zsh/.zshenv" },
  { "zprofile", "zsh/.zprofile" },
  { "zshrc", "zsh/.zshrc" },
  { "prompt.zsh", "zsh/prompt.zsh" },
  { "terminal.zsh", "zsh/terminal.zsh" },
})
lib.link_config("shells/shell", {
  { "aliases", "shell/aliases" },
  { "abbreviations", "shell/abbreviations" },
})
