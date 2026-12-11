let
  nixosModule =
    {
      lib,
      pkgs,
      ...
    }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      environment.systemPackages = [ pkgs.xdg-utils ];

      # User associations in ~/.config/mimeapps.list will take precedence
      xdg.mime = {
        enable = true;
        defaultApplications = lib.mapAttrs (_: lib.mkDefault) (import ./_defaults.nix { inherit lib; });
      };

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
