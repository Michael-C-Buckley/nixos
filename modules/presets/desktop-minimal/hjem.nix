{ config, lib, ... }:
{
  imports = [ ./_support.nix ];

  options.custom.presets.desktop-minimal.enable =
    lib.mkEnableOption "the minimal desktop home preset";

  config = lib.mkIf config.custom.presets.desktop-minimal.enable {
    custom.nvim.enable = lib.mkDefault true;
  };
}
