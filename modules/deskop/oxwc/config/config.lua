-- Shared config for oxwm (X11) and oxwc (Wayland).
--
-- Both window managers load this file from their config directory and add that
-- directory to package.path. The two APIs are nearly identical apart from the
-- global's name, so this file keys itself to whichever one is running, applies
-- everything they have in common, then hands off to oxwm.lua or oxwc.lua for
-- the rest.
--
-- Only call functions both APIs have here. oxwm stops loading the config at the
-- first missing function, and it silently skips a key name it doesn't know
-- (use lowercase "bracketleft", not "BracketLeft").

local name = (oxwc and "oxwc") or (oxwm and "oxwm") or error("config.lua: neither oxwc nor oxwm is running")
local wm = oxwc or oxwm

wm.set_terminal("rio")

-- Functions with different names in each API
local compat = {
  set_tag_back_and_forth = wm.set_tag_back_and_forth or wm.tag.set_back_and_forth,
  tag_toggle_view = wm.tag.toggle_view or wm.tag.toggleview,
  tag_toggle = wm.tag.toggle or wm.tag.toggletag,
  tag_view_prev_nonempty = wm.tag.view_prev_nonempty or wm.tag.view_previous_nonempty,
}

-- "Mod4" is Super, "Mod1" is Alt. "Shift" and "Control" combine with either.
local modkey = "Mod4"

local colors = {
  fg = "#c0cbf5",
  bg = "#1a1b26",
  blue = "#7aa2f7",
  lavender = "#929dcc",
  grey = "#4d4d4d",
  dark = "#414565",
  cyan = "#0db9d7",
  green = "#9ece6a",
  red = "#f7768e",
  purple = "#ad8ee6",
}

local tags = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0" }

-- Basics
wm.set_modkey(modkey)
wm.set_tags(tags)
compat.set_tag_back_and_forth(true)
-- The pointer jumps to the window that gets keyboard focus, and follows a window sent to another monitor
wm.monitor.warp_cursor(true)
wm.monitor.warp_cursor_on_send(true)

-- Layouts: "scrolling" (niri style strip) and "tiling" (dwm master/stack)
wm.set_layout("tiling")
wm.set_layout_symbol("scrolling", "[S]")
wm.set_layout_symbol("tiling", "[T]")
wm.set_floating_position("center")

-- Appearance
wm.border.set_width(2)
wm.border.set_focused_color(colors.lavender)
wm.border.set_unfocused_color(colors.grey)
-- oxwm takes horizontal and vertical gaps, oxwc takes one value and ignores the second
wm.gaps.set_inner(10, 10)
wm.gaps.set_outer(10, 10)
wm.gaps.set_smart(false)

-- Window rules: oxwc reads `class` as the Wayland app_id. Matches are exact, including case.
wm.rule.add({ class = "pavucontrol", floating = true })
wm.rule.add({ class = "mpv", width = 0.66 })
-- wm.rule.add({ class = "firefox", tag = 2 })
-- wm.rule.add({ title = "Picture-in-Picture", floating = true })

-- Bar
wm.bar.set_font("monospace:style=Bold:size=10")
wm.bar.set_position("top")
wm.bar.set_scheme_normal(colors.fg, colors.bg, colors.bg)
wm.bar.set_scheme_occupied(colors.fg, colors.dark, colors.dark)
wm.bar.set_scheme_selected(colors.bg, colors.blue, colors.blue)
wm.bar.set_scheme_urgent(colors.bg, colors.red, colors.red)
wm.bar.set_blocks({
  wm.bar.block.ram({ format = "RAM {used}/{total}", interval = 5, color = colors.blue, underline = true }),
  wm.bar.block.battery({
    format = "Bat: {}%",
    charging = "+ Bat: {}%",
    discharging = "- Bat: {}%",
    full = "✓ Bat: {}%",
    interval = 30,
    color = colors.green,
    underline = true,
  }),
  wm.bar.block.shell({ format = "{}", command = "uname -r", interval = 999999, color = colors.purple }),
  wm.bar.block.datetime({
    format = "{}",
    date_format = "%a %b %d  %H:%M",
    interval = 60,
    color = colors.cyan,
    underline = true,
  }),
})

-- -------------------------- TODO -------------------------------------
-- wallpaper
--

-- The terminal is set per window manager, in oxwm.lua and oxwc.lua.
-- Keybindings: key.bind(modifiers, key, action [, description])
-- oxwm ignores the description, oxwc shows it in the keybind overlay.
-- Pass spawn a single string: oxwm only runs the first element of a list.
local key = wm.key

key.bind({ modkey }, "Return", wm.spawn_terminal(), "Open terminal")
key.bind({ modkey }, "D", wm.spawn("rofi -show drun"), "Launcher")
key.bind({ modkey }, "R", wm.spawn("fuzzel"), "Open fuzzel")
key.bind({ modkey }, "E", wm.spawn("pcmanfm"), "Open file manager")
key.bind({ modkey }, "B", wm.spawn("helium --profile-directory=Default"), "Open Helium")
key.bind(
  { modkey, "Mod1" },
  "B",
  wm.spawn(([[
    exec helium --incognito --ozone-platform=%s --class=helium-incognito \
        --user-data-dir="${XDG_CONFIG_HOME:-$HOME/.config}/helium-incognito"
]]):format(name == "oxwc" and "wayland" or "x11")),
  "Open Helium incognito"
)
key.bind({ modkey, "Control" }, "B", wm.spawn("helium '--profile-directory=Profile 1'"), "Open personal Helium")
key.bind({ modkey }, "Q", wm.client.kill(), "Close window")
key.bind({ modkey, "Shift" }, "Q", wm.quit(), "Quit")
-- oxwc treats restart as an alias of reload
key.bind({ modkey, "Shift" }, "R", wm.restart(), "Reload config")
key.bind({ modkey, "Shift" }, "Slash", wm.show_keybinds(), "Show keybinds")

key.bind({ modkey }, "H", wm.client.focus_stack(-1), "Focus previous")
key.bind({ modkey }, "L", wm.client.focus_stack(1), "Focus next")
key.bind({ modkey, "Shift" }, "H", wm.client.move_stack(-1), "Move window back")
key.bind({ modkey, "Shift" }, "L", wm.client.move_stack(1), "Move window forward")

key.bind({ modkey }, "Space", wm.spawn("fuzzel"), "Open fuzzel")
key.bind({ modkey }, "V", wm.client.toggle_floating(), "Toggle floating")
key.bind({ modkey, "Shift" }, "F", wm.client.toggle_fullscreen(), "Toggle fullscreen")
key.bind({ modkey }, "Minus", wm.layout.cycle_width(-1), "Narrower column")
key.bind({ modkey }, "Equal", wm.layout.cycle_width(1), "Wider column")

key.bind({ modkey, "Shift" }, "S", wm.layout.set("scrolling"), "Scrolling layout")
key.bind({ modkey, "Shift" }, "T", wm.layout.set("tiling"), "Tiling layout")
key.bind({ modkey }, "N", wm.layout.cycle(), "Next layout")
key.bind({ modkey }, "bracketleft", wm.set_master_factor(-5), "Shrink master")
key.bind({ modkey }, "bracketright", wm.set_master_factor(5), "Grow master")
key.bind({ modkey }, "I", wm.inc_num_master(1), "More masters")
key.bind({ modkey }, "O", wm.inc_num_master(-1), "Fewer masters")
key.bind({ modkey }, "A", wm.toggle_gaps(), "Toggle gaps")
key.bind({ modkey, "Mod1" }, "Space", wm.toggle_bar(), "Toggle bar")

key.bind({ modkey }, "Comma", wm.monitor.focus(-1), "Focus previous monitor")
key.bind({ modkey }, "Period", wm.monitor.focus(1), "Focus next monitor")
key.bind({ modkey, "Shift" }, "Comma", wm.monitor.tag(-1), "Send to previous monitor")
key.bind({ modkey, "Shift" }, "Period", wm.monitor.tag(1), "Send to next monitor")

key.bind({ modkey }, "Tab", wm.tag.view_next_nonempty(), "Next occupied tag")
key.bind({ modkey, "Shift" }, "Tab", compat.tag_view_prev_nonempty(), "Previous occupied tag")

-- Tags are 0-indexed in the API, so tag "1" is index 0
for i = 1, #tags do
  local k = tostring(i % 10)
  key.bind({ modkey }, k, wm.tag.view(i - 1))
  key.bind({ modkey, "Shift" }, k, wm.tag.move_to(i - 1))
  key.bind({ modkey, "Control" }, k, compat.tag_toggle_view(i - 1))
  key.bind({ modkey, "Control", "Shift" }, k, compat.tag_toggle(i - 1))
end

-- Chords: press the first key with its modifiers, then the rest within two seconds.
-- Both APIs accept this list-of-presses form.
key.chord({ { { modkey }, "X" }, { {}, "F" } }, wm.spawn("helium"), "Launch helium")
key.chord({ { { modkey }, "X" }, { {}, "T" } }, wm.spawn_terminal(), "Launch terminal")

-- Media keys (oxwm has no keysym for XF86AudioMicMute yet and skips that bind)
key.bind({}, "XF86AudioRaiseVolume", wm.spawn("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), "Volume up")
key.bind({}, "XF86AudioLowerVolume", wm.spawn("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), "Volume down")
key.bind({}, "XF86AudioMute", wm.spawn("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), "Toggle speaker mute")
key.bind({}, "XF86AudioMicMute", wm.spawn("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), "Toggle microphone mute")
key.bind({}, "XF86AudioPlay", wm.spawn("playerctl play-pause"), "Play/pause")
key.bind({}, "XF86AudioPause", wm.spawn("playerctl play-pause"), "Play/pause")
key.bind({}, "XF86AudioNext", wm.spawn("playerctl next"), "Next track")
key.bind({}, "XF86AudioPrev", wm.spawn("playerctl previous"), "Previous track")

-- Use logind for the laptop panel when running without Noctalia.
-- Kept short: oxwm refuses to spawn a command of 1024 bytes or more.
local function change_backlight(direction)
  return wm.spawn(([[
exec 9>"$XDG_RUNTIME_DIR/%s-backlight.lock"
flock 9 || exit 1
for device in /sys/class/backlight/*; do
  [ -r "$device/brightness" ] || continue
  read -r current < "$device/brightness" || exit 1
  read -r maximum < "$device/max_brightness" || exit 1
  step=$(((maximum + 5) / 10))
  minimum=$(((maximum + 19) / 20))
  value=$((current + %d * step))
  if [ "$value" -lt "$minimum" ]; then value=$minimum; fi
  if [ "$value" -gt "$maximum" ]; then value=$maximum; fi
  exec busctl --system call org.freedesktop.login1 /org/freedesktop/login1/session/auto \
    org.freedesktop.login1.Session SetBrightness ssu backlight "${device##*/}" "$value"
done
]]):format(name, direction))
end

key.bind({}, "XF86MonBrightnessUp", change_backlight(1), "Brightness up")
key.bind({}, "XF86MonBrightnessDown", change_backlight(-1), "Brightness down")

-- Everything specific to this window manager: oxwm.lua or oxwc.lua.
-- Each returns a function that takes the shared values below.
require(name)({
  name = name,
  wm = wm,
  key = key,
  modkey = modkey,
  colors = colors,
  tags = tags,
})
