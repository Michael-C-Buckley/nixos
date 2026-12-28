{
  homeModules,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    homeModules.bash
    homeModules.direnv
    homeModules.git
    homeModules.starship
    homeModules.zsh
  ];

  targets.genericLinux.enable = true;
  targets.genericLinux.gpu.enable = lib.mkDefault false;
  programs.home-manager.enable = true;
  programs.nh.enable = true;

  home.packages = import ./_packages.nix pkgs ++ [ pkgs.localNvim ];
}
