local rb = require("rootbeer")
local config = rb.toml.read("modules/deskop/noctalia/config/config.toml")

config.wallpaper.directory = config.wallpaper.directory:gsub("@HOME@", function()
  return rb.host.home
end)
-- Let Noctalia place the login box on the available outputs.
config.lockscreen_widgets.widget = nil
require("lib/rootbeer").write_toml("noctalia", config)
