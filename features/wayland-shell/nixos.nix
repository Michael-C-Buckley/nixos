# Generic desktop module for things I'm not shipping a
# whole shell like noctalia, such as oxwc (at time of writing)
{
  config,
  pkgs,
  lib,
  ...
}:
{
  options.custom.wayland-shell.enable = lib.mkEnableOption "desktop tools for compositors without a shell";

  config = lib.mkIf config.custom.wayland-shell.enable {
    # Most things but no bar
    environment.systemPackages =
      with pkgs;
      [
        kitty
        fuzzel
        mako
        awww
        grim
        slurp

        # System Utilities
        wl-clipboard
        btop
      ]
      ++ lib.optionals config.hardware.bluetooth.enable [
        pkgs.bluetui
      ];
  };
}
