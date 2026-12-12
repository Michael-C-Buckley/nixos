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
        mangobar = inputs.mangobar.packages.${pkgs.stdenv.hostPlatform.system}.default;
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
