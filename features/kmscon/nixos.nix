# Simple module to try and upgrade the tty experience
{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.services.kmscon.enable {
    fonts = {
      fontconfig.enable = true;
      packages = [ pkgs.lilex ];
    };
    services.kmscon.config = {
      font = "Lilex Nerd Font Mono";
      font-size = 20;
      sb-size = 5000;
    };
  };
}
