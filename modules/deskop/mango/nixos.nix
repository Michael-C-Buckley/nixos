let
  nixosModule =
    {
      inputs,
      pkgs,
      ...
    }:
    {
      _file = __curPos.file;
      key = __curPos.file;

      # My own implementation since I don't like the upstream opinionation
      custom.wayland-shell.enable = true;

      environment.systemPackages = [
        pkgs.mango
        inputs.mangobar.packages.${pkgs.stdenv.hostPlatform.system}.default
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
in
{
  tags = [ "desktop" ];

  inherit nixosModule;

  config = {
    imports = [ nixosModule ];
    hjem.extraModules = [ ./hjem.nix ];
  };
}
