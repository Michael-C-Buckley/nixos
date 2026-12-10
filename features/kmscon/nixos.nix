# Simple module to try and upgrade the tty experience
{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkMerge [
    { services.kmscon.enable = lib.mkDefault true; }
    (lib.mkIf config.services.kmscon.enable {
      fonts = {
        fontconfig.enable = true;
        packages = [ pkgs.lilex ];
      };
      services.kmscon.config = {
        font = "JetBrains Mono NL";
        font-size = 20;
        sb-size = 5000;
      };
    })
  ];
}
