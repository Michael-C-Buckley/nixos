let
  nixosModule =
    {
      config,
      inputs,
      lib,
      pkgs,
      ...
    }:
    let
      mangobar = inputs.mangobar.packages.${pkgs.stdenv.hostPlatform.system}.default;
      mangobar-toggle = pkgs.writeShellApplication {
        name = "mangobar-toggle";
        runtimeInputs = [
          config.systemd.package
          pkgs.util-linux
        ];
        text = ''
          exec 9>"$XDG_RUNTIME_DIR/mangobar-toggle.lock"
          flock 9

          state=$(systemctl --user show --property=ActiveState --value mangobar.service)
          case "$state" in
            active|activating|reloading) systemctl --user stop mangobar.service ;;
            *) systemctl --user start mangobar.service ;;
          esac
        '';
      };
    in
    {
      _file = __curPos.file;
      key = __curPos.file;

      # My own implementation since I don't like the upstream opinionation
      custom.wayland-shell.enable = true;

      environment.systemPackages = builtins.attrValues {
        inherit (pkgs)
          mango
          wayshot
          brightnessctl
          playerctl
          fuzzel
          mako
          awww
          wl-clipboard
          btop
          luciole
          ;
        inherit mangobar mangobar-toggle;
      };

      systemd.user.services.mangobar = {
        description = "Mango status bar";
        wantedBy = [ "mango-session.target" ];
        partOf = [ "mango-session.target" ];
        unitConfig.ConditionEnvironment = [
          "WAYLAND_DISPLAY"
          "MANGO_INSTANCE_SIGNATURE"
        ];
        serviceConfig = {
          Type = "exec";
          ExecStart = lib.getExe mangobar;
          Restart = "on-failure";
        };
      };

      xdg.portal = {
        enable = true;

        extraPortals = with pkgs; [
          xdg-desktop-portal-luminous
          xdg-desktop-portal-gtk
        ];

        config.mango = {
          default = [ "gtk" ];
          "org.freedesktop.impl.portal.Secret" = [ "oo7" ];
          "org.freedesktop.impl.portal.ScreenCast" = [ "luminous" ];
          "org.freedesktop.impl.portal.ScreenShot" = [ "luminous" ];
          "org.freedesktop.impl.portal.FileChooser" = [
            "luciole"
            "gtk"
          ];
        };
      };

      services.displayManager.sessionPackages = [ pkgs.mango ];

    };
in
{
  tags = [ "desktop" ];

  inherit nixosModule;

  config = {
    imports = [ nixosModule ];
    hjem.extraModules = [ ./hjem.nix ];
  };
}
