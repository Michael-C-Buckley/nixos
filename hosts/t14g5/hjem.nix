{
  imports = [
    ./_umbriel.nix
    ./_kanshi.nix
  ];

  programs.hyprland.extraLuaFiles.personal.content = ./config/hyprland.lua;
}
