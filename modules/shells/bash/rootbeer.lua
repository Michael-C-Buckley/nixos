-- Keep Debian's ~/.bashrc intact. Source the linked config from there.
require("lib/rootbeer").link_config("shells/bash", {
  { "bashrc", "bash/bashrc" },
  { "git.bash", "bash/git.bash" },
  { "prompt.bash", "bash/prompt.bash" },
  { "terminal.bash", "bash/terminal.bash" },
})
