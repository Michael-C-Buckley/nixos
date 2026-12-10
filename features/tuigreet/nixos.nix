{
  config,
  lib,
  pkgs,
  ...
}:
let
  command =
    if lib.elem "oxwc" config.services.displayManager.sessionData.sessionNames then
      "oxwc-session"
    else
      "start-hyprland";
  inherit (config.services.displayManager.sessionData) desktops;
in
{
  config = lib.mkMerge [
    { services.greetd.enable = lib.mkDefault true; }
    (lib.mkIf config.services.greetd.enable {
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
    })
  ];
}
