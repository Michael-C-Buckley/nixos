-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/

hl.config({
  general = {
    allow_tearing = false,
    border_size = 0,
    gaps_in = 5,
    gaps_out = 10,
    layout = "dwindle",
    resize_on_border = true,
  },

  ecosystem = {
    no_update_news = true,
  },

  misc = {
    force_default_wallpaper = 0,
    disable_hyprland_logo = false,
  },

  animations = {
    enabled = true,
  },

  dwindle = {
    preserve_split = true, -- Default says I probably want this
  },

  decoration = {
    rounding = 0,

    shadow = {
      enabled = false,
    },

    blur = {
      enabled = false,
    },
  },
})
-- No Animations
hl.animation({
  leaf = "global",
  enabled = false,
})
