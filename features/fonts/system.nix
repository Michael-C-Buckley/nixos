{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.fonts.enable = lib.mkEnableOption "my font set";

  config = lib.mkIf config.custom.fonts.enable {
    fonts.packages = with pkgs; [
      dejavu_fonts
      jetbrains-mono
      commit-mono
      vista-fonts
      font-awesome
      geist-font
      ibm-plex
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      nerd-fonts.symbols-only
      nerd-fonts.lilex
    ];
  };
}
