{
  config,
  lib,
  pkgs,
  ...
}:
let
  on = lib.mkDefault true;
in
{
  options.custom.presets.desktop.enable = lib.mkEnableOption "the desktop home preset";

  config = lib.mkIf config.custom.presets.desktop.enable {
    custom = {
      presets.desktop-minimal.enable = on;
      beer.enable = on;
      kitty.enable = on;
      helix.enable = on;
      umbriel.enable = on;
      gram.enable = on;
    };
    programs.noctalia.enable = on;
    packages = import ./_hjem-packages.nix pkgs;
  };
}
