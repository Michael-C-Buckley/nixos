{
  config,
  lib,
  modules,
  pkgs,
  ...
}:
{
  imports = [ modules.hyprland ];

  config = lib.mkIf config.programs.hyprland.enable {
    environment.systemPackages = import ./_packages.nix pkgs;
  };
}
