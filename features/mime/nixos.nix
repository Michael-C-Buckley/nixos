{
  config,
  lib,
  pkgs,
  ...
}:
{
  # xdg.mime is on by default, so it can't say whether a host wants these
  options.custom.mime.enable = lib.mkEnableOption "my default applications";

  config = lib.mkIf config.custom.mime.enable {
    environment.systemPackages = [ pkgs.xdg-utils ];

    # User associations in ~/.config/mimeapps.list will take precedence
    xdg.mime = {
      enable = true;
      defaultApplications = lib.mapAttrs (_: lib.mkDefault) (import ./_defaults.nix { inherit lib; });
    };
  };
}
