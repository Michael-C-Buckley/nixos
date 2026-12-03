{ config, lib, ... }:
{
  options.custom.starship.enable = lib.mkEnableOption "my Starship prompt config";

  config = lib.mkIf config.custom.starship.enable {
    xdg.config.files."starship.toml".source = ./config/default.toml;
  };
}
