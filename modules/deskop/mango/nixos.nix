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
      mangoConfig = pkgs.writers.writeTOML "mango-config" (
        lib.recursiveUpdate (builtins.fromTOML (builtins.readFile ./config/config.toml)) {
          global = {
            cursor_theme = "Nordzy-cursors-white";
            cursor_size = 24;
            exec_once = [
              "dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_ID SSH_AUTH_SOCK QT_PLUGIN_PATH QT_QPA_PLATFORMTHEME XCURSOR_THEME XCURSOR_SIZE"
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
        }
      );
      # Mango shields ext-image-copy sessions. Use Grim's wlr-screencopy
      # fallback for this one shot, leaving shields for ongoing shares intact.
      privateGrim = pkgs.grim.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace main.c --replace-fail \
            'strcmp(interface, ext_output_image_capture_source_manager_v1_interface.name) == 0' 'false'
        '';
      });
      mango-screenshot = pkgs.writeShellApplication {
        name = "mango-screenshot";
        runtimeInputs = [
          pkgs.slurp
          pkgs.moreutils
          pkgs.wl-clipboard
        ];
        text = ''
          geometry=$(slurp) || exit 0
          # Only replace the clipboard if the selection produced an image.
          if [[ "''${1:-}" == --private ]]; then
            ${lib.getExe privateGrim} -c -g "$geometry" - | ifne wl-copy --sensitive --type image/png
          else
            ${lib.getExe pkgs.grim} -g "$geometry" - | ifne wl-copy --type image/png
          fi
        '';
      };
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

      hjem.users = lib.mkIf (config.custom.users.michael.enable or false) {
        michael.xdg.config.files."mango/config.toml".source = mangoConfig;
      };

      environment.systemPackages = builtins.attrValues {
        inherit (pkgs)
          mango
          brightnessctl
          playerctl
          fuzzel
          mako
          awww
          wl-clipboard
          btop
          luciole
          ;
        inherit mango-screenshot mangobar mangobar-toggle;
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

  config.imports = [ nixosModule ];
}
