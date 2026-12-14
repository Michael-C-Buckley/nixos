let
  nixosModule =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      defaultApplications = lib.mapAttrs (_: lib.mkDefault) (import ./_defaults.nix { inherit lib; });
    in
    {
      _file = __curPos.file;
      key = __curPos.file;
      environment.systemPackages = [ pkgs.xdg-utils ];

      # User associations in ~/.config/mimeapps.list will take precedence
      xdg.mime = {
        enable = true;
        inherit defaultApplications;
      };

      hjem.users = lib.mkIf (config.custom.users.michael.enable or false) {
        michael.xdg.mime-apps.default-applications = defaultApplications;
      };
    };
in
{
  tags = [ "desktop" ];

  inherit nixosModule;

  config.imports = [ nixosModule ];
}
