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
  capturePrivacy = pkgs.writeShellApplication {
    name = "umbriel-capture-privacy";
    runtimeInputs = [
      pkgs.umbriel
      pkgs.jq
      pkgs.libnotify
      pkgs.util-linux
    ];
    text = ''
      exec 9>"''${XDG_RUNTIME_DIR:?}/umbriel-capture-privacy-''${WAYLAND_DISPLAY:?}.lock"
      flock 9

      if [[ "''${1:-}" == enable ]]; then
        umbriel config-replace ${lib.escapeShellArg protectedConfig} >/dev/null
        exit
      fi

      rules=$(umbriel config get window_rule --json)
      if jq -e '.value | any(.block_capture == true)' <<<"$rules" >/dev/null; then
        target=${lib.escapeShellArg unprotectedConfig}
        state=off
      else
        target=${lib.escapeShellArg protectedConfig}
        state=on
      fi

      if ! umbriel config-replace "$target" >/dev/null; then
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
      }
    ];
    xdg.config.files = {
      "umbriel/config.toml".source = format.generate "umbriel.toml" cfg.settings;
      "umbriel/config-unredacted.toml".source = format.generate "umbriel-unredacted.toml" (
        cfg.settings
        // {
          window_rule = removeCaptureBlocks cfg.settings.window_rule;
          layer_rule = removeCaptureBlocks cfg.settings.layer_rule;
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
