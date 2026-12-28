{ hjemModules, lib, ... }:
{
  imports = [
    hjemModules.desktop
    hjemModules.hyprland
  ];

  programs.hyprland.enable = lib.mkDefault true;
}
