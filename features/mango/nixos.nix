{
  config,
  pkgs,
  lib,
  ...
}:
{
  options.custom.mango = {
    enable = lib.mkEnableOption { };
  };

  # My own implementation since I don't like the upstream opinionation
  config = lib.mkIf config.custom.mango.enable {
    custom.wayland-shell.enable = true;

    environment.systemPackages = with pkgs; [
      mango
      waybar
    ];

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
      };
    };

    services.displayManager.sessionPackages = [ pkgs.mango ];
  };
}
