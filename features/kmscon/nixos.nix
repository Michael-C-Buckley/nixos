# Simple module to try and upgrade the tty experience
{ pkgs, ... }: {
  fonts = {
    fontconfig.enable = true;
    packages = [ pkgs.lilex ];
  };
  services.kmscon = {
    enable = true;

    config = {
      font = "Lilex Nerd Font Mono";
      font-size = 20;
      sb-size = 5000;
    };
  };
}
