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
      inherit (config.services.displayManager.sessionData) desktops;
      command = "start-hyprland";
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
              initial_session = {
                user = "michael";
                inherit command;
              };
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
