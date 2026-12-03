{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.mime.enable = lib.mkEnableOption "my default applications";

  config = lib.mkIf config.custom.mime.enable {
    packages = [
      pkgs.xdg-utils
      pkgs.shared-mime-info
    ];
    xdg.mime-apps.default-applications = lib.mapAttrs (_: lib.mkDefault) (
      import ./_defaults.nix { inherit lib; }
    );
  };
}
