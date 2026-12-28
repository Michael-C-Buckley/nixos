{
  hjemModules,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    hjemModules.desktop-minimal
    hjemModules.dux
    hjemModules.umbriel
    hjemModules.noctalia
  ];

  programs.noctalia.enable = lib.mkDefault true;
  packages = import ./_hjem-packages.nix pkgs;
}
