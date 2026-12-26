local rb = require("rootbeer")
local files = {
  { "portable.lua", "hypr/hyprland.lua" },
  { "hyprland.lua", "hypr/personal.lua" },
}
for _, name in ipairs({ "binds", "input", "lookfeel", "noctalia", "private_capture", "windowrules" }) do
  table.insert(files, { name .. ".lua", "hypr/" .. name .. ".lua" })
end
require("lib/rootbeer").link_config("deskop/hyprland", files)

rb.link_file("modules/deskop/hyprland/config/exec-once.sh", "~/.local/bin/hyprland-exec-once")
rb.link_file("modules/deskop/hyprland/config/private-screenshot.sh", "~/.local/bin/hypr-private-screenshot")
