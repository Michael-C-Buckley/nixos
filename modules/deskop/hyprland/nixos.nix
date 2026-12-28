let
  nixosModule =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      config = lib.mkMerge [
        { programs.hyprland.enable = lib.mkDefault true; }
        (lib.mkIf config.programs.hyprland.enable {
          programs.hyprland.withUWSM = true;
          security.polkit.enablePkexecWrapper = true;
          environment = {
            sessionVariables = {
              NIXOS_OZONE_WL = "1";
              ELECTRON_OZONE_PLATFORM_HINT = "auto";
              GDK_BACKEND = "wayland,x11";
              QT_QPA_PLATFORM = "wayland;xcb";
              _JAVA_AWT_WM_NONREPARENTING = "1";
              HYPERLAND_TERMINAL = "beer";
            };
            systemPackages = import ./_packages.nix pkgs;
          };
        })
      ];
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
