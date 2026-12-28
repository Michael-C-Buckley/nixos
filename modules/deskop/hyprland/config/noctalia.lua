-- For v5
local ipc = "noctalia msg "
local mainMod = "SUPER"
local private = require("private_capture")

hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd(ipc .. "panel-toggle launcher"))
hl.bind(mainMod .. " + ALT + Space", hl.dsp.exec_cmd(ipc .. "bar-toggle"))
hl.bind(mainMod .. " + CTRL + L", hl.dsp.exec_cmd(ipc .. "session lock"))
hl.bind(mainMod .. " + comma", hl.dsp.exec_cmd(ipc .. "settings-toggle"))
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd(ipc .. "screenshot-region"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(ipc .. "brightness-up 10"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(ipc .. "brightness-down 10"), { locked = true, repeating = true })

-- Noctalia Settings
hl.window_rule({
  match = { class = "dev.noctalia.Noctalia" },
  float = true,
  size = { 1080, 920 },
})

-- Noctalia renders notification toasts from every source through this layer.
-- Redact their contents from portal screenshots and screen sharing.
private.layer_rule({
  match = { namespace = "^noctalia-notification$" },
  no_screen_share = true,
})
