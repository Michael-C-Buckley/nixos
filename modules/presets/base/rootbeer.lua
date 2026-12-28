local rb = require("rootbeer")

rb.packages({
  "age",
  "bat",
  "direnv",
  "dust",
  "eza",
  "fd",
  "fzf",
  "jq",
  "ripgrep",
  "rsync",
  "zoxide",
})

require("modules/cli/git/rootbeer")
require("modules/editors/nvim/rootbeer")
require("modules/shells/bash/rootbeer")
require("modules/shells/starship/rootbeer")
require("modules/shells/zsh/rootbeer")
