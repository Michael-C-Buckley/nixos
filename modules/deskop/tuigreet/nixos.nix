{
  tags = [ "desktop" ];

  config =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.services.displayManager.sessionData) desktops sessionNames;
      command =
        if lib.elem "umbriel" sessionNames then
          "start-umbriel"
        else if lib.elem "oxwc" sessionNames then
          "oxwc-session"
        else
          "start-hyprland";
    in
    {
      _file = __curPos.file;
      key = __curPos.file;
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
    };
}
