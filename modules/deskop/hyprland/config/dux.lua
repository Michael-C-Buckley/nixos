local ipc = "dms ipc call "
local mainMod = "SUPER"
local private = require("private_capture")

hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd(ipc .. "launcher toggle"))
hl.bind(mainMod .. " + ALT + Space", hl.dsp.exec_cmd(ipc .. "bar toggle index 0"))
hl.bind(mainMod .. " + CTRL + L", hl.dsp.exec_cmd(ipc .. "lock lock"))
hl.bind(mainMod .. " + comma", hl.dsp.exec_cmd(ipc .. "settings toggle"))
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("dms screenshot region"))

-- An empty device selects Dux's preferred brightness devices.
hl.bind(
  "XF86MonBrightnessUp",
  hl.dsp.exec_cmd(ipc .. 'brightness increment 10 ""'),
  { locked = true, repeating = true }
)
hl.bind(
  "XF86MonBrightnessDown",
  hl.dsp.exec_cmd(ipc .. 'brightness decrement 10 ""'),
  { locked = true, repeating = true }
)

hl.window_rule({
  match = { class = "^(dev[.]duxlabs[.]shell|com[.]danklinux[.]dms)$" },
  float = true,
  opaque = true,
})

private.layer_rule({
  match = { namespace = "^dms:(notification-popup|toast)$" },
  no_screen_share = true,
})
