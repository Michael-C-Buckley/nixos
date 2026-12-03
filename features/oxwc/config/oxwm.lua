-- oxwm (X11) only. config.lua runs first and passes in the shared values.
-- Reload with Mod+Shift+R.
--
-- No equivalent here yet for these oxwc settings:
--   focus follows mouse, key repeat and input devices (set them in the X server),
--   layout.maximize (Mod+F), and the grim/slurp screenshot (Mod+S).

---@param ctx { wm: table, key: table, modkey: string, colors: table<string, string>, tags: string[] }
return function(ctx)
  local wm = ctx.wm

  wm.set_terminal("kitty")
end
