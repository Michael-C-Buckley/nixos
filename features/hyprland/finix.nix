{ modules, pkgs, ... }:
{
  imports = [ modules.hyprland ];

  programs.hyprland.enable = true;
  environment.systemPackages = import ./_packages.nix pkgs;
}
