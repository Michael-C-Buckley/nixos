-- oxwc (Wayland) only. config.lua runs first and passes in the shared values.
-- oxwc reloads when any .lua file in this directory is saved. A Lua error
-- keeps the previous config running and shows a notification.

---@param ctx { wm: table, key: table, modkey: string, colors: table<string, string>, tags: string[] }
return function(ctx)
  local wm, key, modkey = ctx.wm, ctx.key, ctx.modkey

  -- beer is Wayland only
  wm.set_terminal("beer")

  -- Moving the pointer into a window focuses it
  wm.set_focus_follows_mouse(true)
  -- X11 apps and games draw in real pixels on a scaled monitor instead of being stretched
  -- wm.set_xwayland_unscaled(true)
  wm.set_repeat_rate(35, 200)
  -- wm.set_cursor_theme("Adwaita", 24)
  -- oxwm draws its own bar, oxwc runs it as a separate client
  wm.autostart({ "oxwc-bar" })
  wm.bar.set_height(20)

  -- Tiling layout defaults
  wm.layout.set_master_factor(0.55)
  wm.layout.set_num_master(1)

  -- Input (under X11 this comes from the X server instead)
  wm.input.keyboard({ layout = "us", variant = "", options = "" })
  wm.input.touchpad({ tap = true, natural_scroll = false, accel_profile = "adaptive" })
  -- wm.input.mouse({ scroll_factor = 1.5 })

  -- I need to improve and revise this
  for _, app_id in ipairs({
    "helium-incognito",
    "signal",
    "Signal",
    "signal-desktop",
    "org.signal.Signal",
    "org.signal.signal",
    "telegram-desktop",
    "TelegramDesktop",
    "telegramdesktop",
    "org.telegram.desktop",
  }) do
    wm.rule.add({ app_id = app_id, block_screen_capture = true })
  end

  key.bind({ modkey }, "F", wm.layout.maximize(), "Maximize column")
  key.bind(
    { modkey },
    "S",
    wm.spawn([[
    region=$(slurp) || exit
    screenshot=$(mktemp) || exit 1
    trap 'rm -f "$screenshot"' EXIT
    grim -g "$region" "$screenshot" && wl-copy --type image/png < "$screenshot"
]]),
    "Copy region screenshot"
  )

  -- Outputs (optional)
  -- wm.output.set("DP-1", { mode = "2560x1440@144", position = { x = 0, y = 0 }, scale = 1 })
  -- wm.output.set("eDP-1", { position = { x = 2560, y = 0 }, transform = "90", off = false })
end
