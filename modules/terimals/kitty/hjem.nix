{ config, lib, ... }:
{
  options.custom.kitty.enable = lib.mkEnableOption "my kitty config";

  config = lib.mkIf config.custom.kitty.enable {
    xdg.config.files = {
      "kitty/kitty.conf".source = ./config/kitty.conf;
      "kitty/tab_bar.py".source = ./config/tab_bar.py;
    };
  };
}
