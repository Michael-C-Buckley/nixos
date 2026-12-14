{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.custom.umbriel;
  format = pkgs.formats.toml { };
  configDir = "${config.xdg.config.directory}/umbriel";
  protectedConfig = "${configDir}/config.toml";
  unprotectedConfig = "${configDir}/config-unredacted.toml";
  removeCaptureBlocks = map (rule: builtins.removeAttrs rule [ "block_capture" ]);
  screenshotOverlayRules = [
    {
      match.namespace = "^noctalia-screenshot-region$";
      block_capture = true;
    }
  ];
  capturePrivacy = pkgs.writeShellApplication {
    name = "umbriel-capture-privacy";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.umbriel
      pkgs.jq
      pkgs.libnotify
      pkgs.noctalia
      pkgs.util-linux
    ];
    text = ''
      protected_config=${lib.escapeShellArg protectedConfig}
      unprotected_config=${lib.escapeShellArg unprotectedConfig}
      mode="''${1:-toggle}"

      replace_config() {
        umbriel config-replace "$1" >/dev/null
      }

      restore_privacy() {
        if ! replace_config "$protected_config"; then
          notify-send -u critical "Umbriel capture privacy could not be restored" \
            "Open the screen-share picker to re-enable it." || true
          exit 1
        fi
      }

      screenshot_overlay_visible() {
        umbriel layers --json | jq -e 'any(.[]; .namespace == "noctalia-screenshot-region")' >/dev/null
      }

      take_private_screenshot() {
        if screenshot_overlay_visible; then
          return
        fi

        local directory="$XDG_RUNTIME_DIR/umbriel-private-screenshots"
        install -d -m 700 -- "$directory"

        if [[ "$privacy_enabled" == true ]]; then
          trap restore_privacy EXIT
          trap 'exit 129' HUP
          trap 'exit 130' INT
          trap 'exit 143' TERM
          replace_config "$unprotected_config"
        fi

        local reply
        if ! reply=$(timeout 2s noctalia msg screenshot-region --freeze-screen --show-cursor \
          --no-annotate --no-pipe-to-command --copy-to-clipboard --save-to-file \
          --format png --directory "$directory" --filename-pattern 'screenshot-private-%Y%m%d-%H%M%S' \
          --no-append-mode-suffix) || [[ "$reply" != ok ]]; then
          notify-send -u critical "Could not start Noctalia's private screenshot" "$reply" || true
          return 1
        fi

        # Noctalia maps the region overlay after its frozen capture is ready.
        if [[ "$privacy_enabled" == true ]]; then
          local deadline=$((SECONDS + 5))
          until screenshot_overlay_visible; do
            if (( SECONDS >= deadline )); then
              notify-send -u critical "Noctalia's screenshot overlay did not appear" || true
              return 1
            fi
            sleep 0.025
          done
        fi
      }

      exec 9>"''${XDG_RUNTIME_DIR:?}/umbriel-capture-privacy-''${WAYLAND_DISPLAY:?}.lock"
      flock 9

      if [[ "$mode" == enable ]]; then
        replace_config "$protected_config"
        exit
      fi

      privacy_enabled=$(umbriel config get window_rule --json | jq -r '.value | any(.block_capture == true)')
      if [[ "$mode" == screenshot ]]; then
        take_private_screenshot
        exit
      fi

      if [[ "$privacy_enabled" == true ]]; then
        target="$unprotected_config"
        state=off
      else
        target="$protected_config"
        state=on
      fi

      if ! replace_config "$target"; then
        notify-send -u critical "Could not switch Umbriel capture privacy"
        exit 1
      fi
      notify-send "Umbriel capture privacy: $state" || true
    '';
  };
  sharePicker = pkgs.writeShellScript "umbriel-private-share-picker" ''
    ${lib.getExe capturePrivacy} enable || exit 1
    exec ${pkgs.xdg-desktop-portal-umbriel}/libexec/umbriel-share-picker "$@"
  '';
in
{
  options.custom.umbriel = {
    enable = lib.mkEnableOption "my Umbriel config";
    settings = lib.mkOption {
      inherit (format) type;
      default = { };
      description = "Umbriel settings merged with the shared base TOML.";
    };
  };
  config = lib.mkIf cfg.enable {
    custom.umbriel.settings = lib.mkMerge [
      (lib.mapAttrsRecursive (_: lib.mkDefault) (
        builtins.fromTOML (builtins.readFile ./config/config.toml)
      ))
      {
        keybinds."Mod+Ctrl+Shift+P" = lib.mkDefault {
          action = "spawn ${lib.getExe capturePrivacy}";
          repeat = false;
        };
        keybinds."Mod+Ctrl+Shift+S" = lib.mkDefault {
          action = "spawn ${lib.getExe capturePrivacy} screenshot";
          repeat = false;
        };
      }
    ];
    xdg.config.files = {
      "umbriel/config.toml".source = format.generate "umbriel.toml" (
        cfg.settings // { layer_rule = cfg.settings.layer_rule ++ screenshotOverlayRules; }
      );
      "umbriel/config-unredacted.toml".source = format.generate "umbriel-unredacted.toml" (
        cfg.settings
        // {
          window_rule = removeCaptureBlocks cfg.settings.window_rule;
          layer_rule = removeCaptureBlocks cfg.settings.layer_rule ++ screenshotOverlayRules;
        }
      );
      "xdg-desktop-portal-umbriel/config.toml".source = lib.mkIf (!config.environment.genericLinux) (
        format.generate "xdg-desktop-portal-umbriel.toml" {
          screencast.chooser_cmd = toString sharePicker;
        }
      );
    };
  };
}
