local rb = require("rootbeer")
local config = rb.toml.read("modules/deskop/umbriel/config/config.toml")

table.insert(config.general.autostart, "noctalia")
config.keybinds["Mod+Return"] = "spawn kitty"
config.keybinds["Mod+B"] = "spawn x-www-browser"
config.keybinds["Mod+E"] = "spawn xdg-open ."
config.keybinds["Mod+Ctrl+Semicolon"] = "spawn systemctl poweroff"
table.insert(config.layer_rule, {
  match = { namespace = "^noctalia-screenshot-region$" },
  block_capture = true,
})

local outputs = "~/.config/umbriel/outputs.toml"
if rb.is_file(outputs) then
  config.output = assert(rb.toml.read(outputs).output, "Expected [output.<name>] in " .. outputs)
end
require("lib/rootbeer").write_toml("umbriel", config)
