{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.wayland-shell.enable = lib.mkEnableOption "desktop tools for compositors without a shell";

  config = lib.mkIf config.custom.wayland-shell.enable {
    custom.rio.enable = lib.mkDefault true;

    packages = with pkgs; [
      brightnessctl
      playerctl
      fuzzel
      mako
      awww
      grim
      slurp
      wl-clipboard
      btop
      luciole
    ];
  };
}
