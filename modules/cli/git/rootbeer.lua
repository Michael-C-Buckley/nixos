require("rootbeer").packages({ "git", "delta" })
require("lib/rootbeer").link_config("cli/git", {
  { "common.inc", "git/common.inc" },
  { "rootbeer.inc", "git/config" },
  { "ignore", "git/ignore" },
})
