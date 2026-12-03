{
  config,
  lib,
  pkgs,
  ...
}:
let
  command = if config.custom.oxwc.enable then "oxwc-session" else "start-hyprland";
  inherit (config.services.displayManager.sessionData) desktops;
in
{
  config = lib.mkIf config.services.greetd.enable {
    services.greetd = {
      useTextGreeter = true;
      settings = {
        default_session = {
          command = lib.escapeShellArgs [
            (lib.getExe pkgs.tuigreet)
            "--remember-session"
            "--sessions"
            "${desktops}/share/wayland-sessions"
            "--cmd"
            command
            "--xsessions"
            "${desktops}/share/xsessions"
          ];
          user = lib.mkDefault "greeter";
        };
      };
    };
  };
}
