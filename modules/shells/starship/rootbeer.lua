require("rootbeer").package("starship")
require("lib/rootbeer").link_config("shells/starship", {
  { "default.toml", "starship.toml" },
})
