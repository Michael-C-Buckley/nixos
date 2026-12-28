local home = os.getenv("HOME")
local dir = home .. "/.config/hypr/"
package.path = dir .. "?.lua;" .. package.path

local bin = home .. "/.local/bin"
local path = os.getenv("PATH")
if not (":" .. path .. ":"):find(":" .. bin .. ":", 1, true) then
  hl.env("PATH", bin .. ":" .. path)
end
hl.env("HYPRLAND_TERMINAL", os.getenv("HYPRLAND_TERMINAL") or "kitty")
hl.env("HYPRLAND_BROWSER", os.getenv("HYPRLAND_BROWSER") or "x-www-browser")
hl.env("HYPRLAND_FILE_MANAGER", os.getenv("HYPRLAND_FILE_MANAGER") or "xdg-open .")

require("personal")
require("noctalia")
local monitors = io.open(dir .. "monitors.lua")
if monitors then
  monitors:close()
  require("monitors")
end

hl.on("hyprland.start", function()
  hl.exec_cmd(
    "dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP XDG_SESSION_TYPE"
      .. "; exec hyprland-exec-once noctalia"
  )
end)
