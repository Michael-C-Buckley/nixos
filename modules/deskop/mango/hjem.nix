{ pkgs, lib, ... }:
let
  config = builtins.fromTOML (builtins.readFile ./config/config.toml);
  extraConfig = {
    global = {
      cursor_theme = "Nordzy-cursors-white";
      cursor_size = 24;
      exec_once = [
        "dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_ID SSH_AUTH_SOCK QT_PLUGIN_PATH QT_QPA_PLATFORMTHEME XCURSOR_THEME XCURSOR_SIZE"
        "mangobar"
        "kanshi -c /home/michael/.config/kanshi/config"
      ];
    };
    env = {
      # TODO: review these
      PATH = "/etc/profiles/per-user/michael/bin:/home/michael/.local/bin:/run/wrappers/bin:/run/current-system/sw/bin";
      XDG_DATA_DIRS = "/home/michael/.local/share:/etc/profiles/per-user/michael/share:/run/current-system/sw/share:/nix/var/nix/profiles/default/share:/usr/local/share:/usr/share:/var/lib/snapd/desktop";
      SSH_AUTH_SOCK = "/run/user/1000/ssh-agent";
      QT_QPA_PLATFORMTHEME = "qt5ct";
      QT_PLUGIN_PATH = "/etc/profiles/per-user/michael/lib/qt-5.15.19/plugins:/etc/profiles/per-user/michael/lib/qt-6/plugins";
      QML2_IMPORT_PATH = "/etc/profiles/per-user/michael/lib/qt-5.15.19/qml:/etc/profiles/per-user/michael/lib/qt-6/qml";
      XDG_CURRENT_DESKTOP = "mango";
      XDG_SESSION_TYPE = "wayland";
    };
  };
in
{
  xdg.config.files = {
    "mango/config.toml".source = pkgs.writers.writeTOML "mango-config" (
      lib.recursiveUpdate config extraConfig
    );
  };
}
