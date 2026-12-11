let
  nixosModule =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      imports = [ (import ../hjem/nixos.nix).nixosModule ];

      options.custom.wayland-shell.enable = lib.mkEnableOption "desktop tools for compositors without a shell";

      config = lib.mkIf config.custom.wayland-shell.enable {
        hjem.extraModules = [
          ./hjem.nix
          (home: {
            custom.wayland-shell.enable = lib.mkDefault true;
            packages = lib.mkIf (home.config.custom.wayland-shell.enable && config.hardware.bluetooth.enable) [
              pkgs.bluetui
            ];
          })
        ];
      };
    };
in
{
  inherit nixosModule;

  config = {
    imports = [ nixosModule ];
    hjem.extraModules = [ ./hjem.nix ];
  };
}
