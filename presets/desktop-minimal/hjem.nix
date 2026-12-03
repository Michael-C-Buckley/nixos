{ config, lib, ... }:
let
  on = lib.mkDefault true;
in
{
  imports = [ ./_support.nix ];

  options.custom.presets.desktop-minimal.enable =
    lib.mkEnableOption "the minimal desktop home preset";

  config = lib.mkIf config.custom.presets.desktop-minimal.enable {
    custom = {
      nvim.enable = on;
      cursor.enable = on;
      gtk.enable = on;
      qt.enable = on;
      mime.enable = on;
    };
  };
}
